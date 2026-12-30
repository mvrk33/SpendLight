package io.github.mvrk33.spendlight

import android.content.Context
import android.content.res.Configuration
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.TextView
import androidx.test.platform.app.InstrumentationRegistry
import org.json.JSONObject
import org.junit.Assert.assertTrue
import org.junit.Test

/** Every smaller widget in every layout, as a home screen puts it together. */
class CardViewsTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()

    private val card = Card(
        title = "Left to spend, without the new ones",
        big = "₹12,34,567",
        line = "₹1,00,000, Wed, 15 September",
        foot = "Set aside ₹40,000 for goals",
        bar = 400,
        icon = "plane",
        rows = List(4) {
            Card.Row("A name that is long", "gift", "Wed, 15 September", "₹18,000 of ₹25,000", 700, it == 1, "id")
        },
        week = List(7) { Card.Day("W", it * 160, it == 3) },
        tap = JSONObject(
            """{"id": "11111111-1111-4111-8111-111111111111", "kind": "paid", "about": "rent",
                "amount": 100, "label": "Paid", "asks": "Did you pay it back?"}""",
        ),
    )

    private fun contextWith(fontScale: Float): Context {
        val app = instrumentation.targetContext
        val config = Configuration(app.resources.configuration).apply { this.fontScale = fontScale }
        return app.createConfigurationContext(config)
    }

    private fun texts(view: View): List<TextView> = when (view) {
        is TextView -> listOf(view)
        is ViewGroup -> (0 until view.childCount).flatMap { texts(view.getChildAt(it)) }
        else -> emptyList()
    }.filter { it.isShown || it.visibility == View.VISIBLE }

    @Test
    fun everyLayoutFitsAlsoWithLargeText() = instrumentation.runOnMainSync {
        for (scale in listOf(1f, 2f)) {
            val context = contextWith(scale)
            val views = CardViews(context)
            val density = context.resources.displayMetrics.density
            for (kind in CardKind.entries) {
                // A list says something in place of its rows, and never beside them.
                val full = if (kind.shape == CardKind.Shape.LIST) {
                    listOf(card.copy(line = ""), card.copy(rows = emptyList()))
                } else {
                    listOf(card)
                }
                val all = full + listOf(
                    views.cardOf(kind, WidgetCards.Shown.Hidden),
                    views.cardOf(kind, WidgetCards.Shown.Later("Open Spendlight")),
                )
                for (one in all) for (fit in CardViews.fitsFor(kind, one, hasButtons = one.tap != null)) {
                    val drawn = views.views(kind, 1, one, fit).apply(context, FrameLayout(context))
                    drawn.measure(
                        View.MeasureSpec.makeMeasureSpec((fit.width * density).toInt(), View.MeasureSpec.EXACTLY),
                        View.MeasureSpec.makeMeasureSpec((fit.height * density).toInt(), View.MeasureSpec.EXACTLY),
                    )
                    drawn.layout(0, 0, drawn.measuredWidth, drawn.measuredHeight)
                    for (text in texts(drawn)) {
                        assertTrue(
                            "$kind $fit at $scale cuts off \"${text.text}\"",
                            text.width == 0 || text.layout == null || text.layout.height <= text.height,
                        )
                        assertTrue(
                            "$kind $fit at $scale leaves out the end of \"${text.text}\"",
                            text.bottom <= (text.parent as View).height,
                        )
                    }
                }
            }
        }
    }
}
