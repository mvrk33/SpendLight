package io.github.mvrk33.spendlight

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.WindowManager
import android.widget.Toast
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference
import java.util.concurrent.Executors
import kotlin.math.max

/**
 * Takes a picture that was shared, such as the receipt of a payment app, and hands it
 * to [ReceiptService]. It shows nothing itself, so that the user stays in the other app.
 *
 * The first time Android asks whether Spendlight may show notifications. Without them
 * this stays, unseen and letting every touch through, until the answer was said: a phone
 * shows no words of an app that is out of sight and may not notify.
 */
class ReceiptActivity : Activity() {
    private val main = Handler(Looper.getMainLooper())

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // Turned while Android was asking. The answer comes to this one.
        if (savedInstanceState != null) return
        val mustAsk = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        if (mustAsk) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), ASK) else read()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        // Whatever the answer is, the receipt was shared.
        read()
    }

    private fun read() {
        val pictures = picturesIn(intent).take(MOST)
        if (pictures.isEmpty()) return finish()
        val clip = ClipData.newRawUri(null, pictures.first())
        pictures.drop(1).forEach { clip.addItem(ClipData.Item(it)) }
        val canNotify = getSystemService(NotificationManager::class.java).areNotificationsEnabled()
        if (!canNotify) {
            left = pictures.size
            waiting = WeakReference(this)
            window.addFlags(WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)
            Toast.makeText(this, getString(R.string.receipt_reading), Toast.LENGTH_SHORT).show()
            main.postDelayed({ finish() }, LONGEST)
        }
        try {
            // The right to read them goes on to the service.
            startService(
                Intent(this, ReceiptService::class.java).setAction(Intent.ACTION_SEND)
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION).apply { clipData = clip },
            )
            if (canNotify) finish()
        } catch (_: Exception) {
            Toast.makeText(this, getString(R.string.receipt_unread), Toast.LENGTH_LONG).show()
            finish()
        }
    }

    override fun onDestroy() {
        main.removeCallbacksAndMessages(null)
        if (waiting?.get() === this) waiting = null
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun picturesIn(intent: Intent): List<Uri> = try {
        when (intent.action) {
            Intent.ACTION_SEND -> listOfNotNull(intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))
            Intent.ACTION_SEND_MULTIPLE ->
                intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM).orEmpty().filterNotNull()
            else -> emptyList()
        }.filter { it.scheme == "content" && it.authority?.startsWith(packageName) != true }
    } catch (_: Exception) {
        // Another app can put anything in there.
        emptyList()
    }

    companion object {
        private const val MOST = 10
        private const val ASK = 1
        private const val LONGEST = 30_000L

        /** Only touched on the main thread, like [left]. */
        private var waiting: WeakReference<ReceiptActivity>? = null
        private var left = 0

        /** Says it over the other app, where no notification can. */
        fun say(context: Context, text: String) {
            val here = waiting?.get()
            Toast.makeText(here ?: context, text, Toast.LENGTH_LONG).show()
            if (--left <= 0) here?.finish()
        }
    }
}

/**
 * Reads the pictures one after the other, has the app's own code understand the words
 * (`receipt` in main.dart, without its database), and says what became of each. No
 * picture is kept.
 */
class ReceiptService : Service() {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var reader: PictureReader? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val clip = intent?.clipData
        val pictures = if (clip == null) emptyList() else (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        for (picture in pictures) worker.execute { read(picture) }
        // Not before the last of them has its answer.
        worker.execute { main.post { stopSelf(startId) } }
        // The right to read them would be gone.
        return START_NOT_STICKY
    }

    private fun read(picture: Uri) {
        val notes = ReceiptNotes(this)
        val number = notes.nextNumber()
        try {
            notes.reading(number)
            val bitmap = open(picture) ?: return notes.unread(number)
            val lines = (reader ?: PictureReader(this).also { reader = it }).read(bitmap)
            bitmap.recycle()
            val answer = ask(lines) ?: return notes.unread(number)
            val id = answer["id"] as String?
            val entry = answer["entry"] as String?
            val isOnlyIfWanted = answer["isOnlyIfWanted"] as Boolean
            // In the inbox before anybody is told so.
            if (id != null && entry != null && !isOnlyIfWanted) QuickAdd(applicationContext).addReceipt(id, entry)
            notes.show(number, answer.mapValues { it.value?.toString() }, isOnlyIfWanted)
        } catch (e: Exception) {
            // The class name only. Messages could carry private details.
            android.util.Log.w("Spendlight", "Receipt: ${e.javaClass.simpleName}")
            notes.unread(number)
        } catch (_: OutOfMemoryError) {
            notes.unread(number)
        }
    }

    /** Not larger than the reader needs. */
    private fun open(picture: Uri): Bitmap? {
        val size = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(picture)?.use { BitmapFactory.decodeStream(it, null, size) }
        if (size.outWidth <= 0 || size.outHeight <= 0) return null
        val options = BitmapFactory.Options()
        options.inSampleSize = 1
        while (max(size.outWidth, size.outHeight) / options.inSampleSize > LONGEST) options.inSampleSize *= 2
        return contentResolver.openInputStream(picture)?.use { BitmapFactory.decodeStream(it, null, options) }
    }

    /** Waits for the answer, which comes on the main thread. */
    private fun ask(lines: List<String>): Map<String, Any?>? {
        val done = java.util.concurrent.ArrayBlockingQueue<Map<String, Any?>>(1)
        var engine: FlutterEngine? = null
        val asked = mapOf(
            "lines" to lines,
            "language" to AppLanguage(this).read(),
            "isLocked" to QuickAdd(applicationContext).isLocked,
        )
        main.post {
            try {
                val loader = FlutterInjector.instance().flutterLoader()
                loader.startInitialization(applicationContext)
                loader.ensureInitializationComplete(applicationContext, null)
                // None of the plugins is needed.
                val new = FlutterEngine(applicationContext, null, false)
                engine = new
                MethodChannel(new.dartExecutor.binaryMessenger, "spendlight/receipt").setMethodCallHandler { call, result ->
                    when (call.method) {
                        "take" -> result.success(asked)
                        "answer" -> {
                            @Suppress("UNCHECKED_CAST")
                            done.offer(call.arguments as Map<String, Any?>)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                }
                new.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "receipt"),
                )
            } catch (e: Exception) {
                android.util.Log.w("Spendlight", "Receipt: ${e.javaClass.simpleName}")
                done.offer(emptyMap())
            }
        }
        val answer = done.poll(WAIT, java.util.concurrent.TimeUnit.SECONDS)
        main.post { engine?.destroy() }
        return answer?.takeIf { it.isNotEmpty() }
    }

    override fun onDestroy() {
        // After what is still being read.
        worker.execute { reader?.close() }
        worker.shutdown()
        super.onDestroy()
    }

    private companion object {
        const val LONGEST = 3200
        const val WAIT = 20L
    }
}

/** What becomes of a shared receipt, as a notification, and as a few words where those are off. */
internal class ReceiptNotes(private val context: Context) {
    private val notifications = context.getSystemService(NotificationManager::class.java)

    fun nextNumber(): Int = synchronized(lock) {
        last = if (last >= FIRST + 49) FIRST else last + 1
        last
    }

    fun reading(number: Int) =
        post(number, context.getString(R.string.receipt_reading), "", isWorking = true)

    fun unread(number: Int) {
        val text = context.getString(R.string.receipt_unread)
        post(number, text, "")
        say(text)
    }

    /** [answer] is what the app's own code says about it. */
    fun show(number: Int, answer: Map<String, String?>, isOnlyIfWanted: Boolean) {
        val title = answer["title"].orEmpty()
        val body = answer["body"].orEmpty()
        val id = answer["id"]
        val action = when {
            id == null -> null
            isOnlyIfWanted -> action(
                answer["count"].orEmpty(),
                ReceiptReceiver.count(
                    context, number, id, answer["entry"].orEmpty(), title,
                    answer["added"].orEmpty(), answer["undo"].orEmpty(),
                ),
            )
            else -> action(answer["undo"].orEmpty(), ReceiptReceiver.undo(context, number, id))
        }
        post(number, title, body, action)
        say("$title\n$body")
    }

    fun remove(number: Int) = notifications.cancel(number)

    private fun action(title: String, intent: PendingIntent): Notification.Action =
        @Suppress("DEPRECATION") Notification.Action.Builder(0, title, intent).build()

    private fun post(
        number: Int, title: String, body: String, action: Notification.Action? = null, isWorking: Boolean = false,
    ) {
        val name = context.getString(R.string.receipt_channel)
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_HIGH),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        builder.setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setAutoCancel(!isWorking)
            .setOnlyAlertOnce(true)
            // The lock screen says that something came in, and not what.
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setContentIntent(
                PendingIntent.getActivity(context, number, AddExpense.appIntent(context), HomeWidget.FLAGS),
            )
        if (isWorking) {
            builder.setProgress(0, 0, true)
            // It would stay for good if the phone ended the app meanwhile.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) builder.setTimeoutAfter(60_000)
        }
        if (action != null) builder.addAction(action)
        notifications.notify(number, builder.build())
    }

    /** The user is still in the other app, and nothing may stay silent. */
    private fun say(text: String) {
        if (notifications.areNotificationsEnabled()) return
        Handler(Looper.getMainLooper()).post { ReceiptActivity.say(context, text) }
    }

    private companion object {
        const val CHANNEL = "receipts"
        const val FIRST = 7100
        val lock = Any()
        var last = FIRST - 1
    }
}

/** The button of such a notification. No other app can reach it. */
class ReceiptReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val number = intent.getIntExtra(NUMBER, 0)
        val id = intent.getStringExtra(ID) ?: return
        val notes = ReceiptNotes(app)
        try {
            when (intent.action) {
                UNDO -> {
                    QuickAdd(app).undo(id)
                    notes.remove(number)
                }
                COUNT -> {
                    QuickAdd(app).addReceipt(id, intent.getStringExtra(ENTRY) ?: return)
                    notes.show(
                        number,
                        mapOf(
                            "id" to id, "title" to intent.getStringExtra(TITLE),
                            "body" to intent.getStringExtra(ADDED), "undo" to intent.getStringExtra(WORD),
                        ),
                        isOnlyIfWanted = false,
                    )
                }
            }
        } catch (_: Exception) {
            notes.unread(number)
        }
    }

    internal companion object {
        private const val UNDO = "io.github.mvrk33.spendlight.UNDO_RECEIPT"
        private const val COUNT = "io.github.mvrk33.spendlight.COUNT_RECEIPT"
        private const val NUMBER = "number"
        private const val ID = "id"
        private const val ENTRY = "entry"
        private const val TITLE = "title"
        private const val ADDED = "added"
        private const val WORD = "undo"

        private fun pending(context: Context, number: Int, intent: Intent): PendingIntent =
            PendingIntent.getBroadcast(context, number, intent.putExtra(NUMBER, number), HomeWidget.FLAGS)

        fun undo(context: Context, number: Int, id: String): PendingIntent = pending(
            context, number, Intent(context, ReceiptReceiver::class.java).setAction(UNDO).putExtra(ID, id),
        )

        fun count(
            context: Context, number: Int, id: String, entry: String, title: String, added: String, undo: String,
        ): PendingIntent = pending(
            context, number,
            Intent(context, ReceiptReceiver::class.java).setAction(COUNT).putExtra(ID, id).putExtra(ENTRY, entry)
                .putExtra(TITLE, title).putExtra(ADDED, added).putExtra(WORD, undo),
        )
    }
}
