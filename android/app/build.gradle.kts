import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Where the key for releases is and how to open it. Never in git. Without it the
// build is signed with the debug key, which is only good for trying things out.
val releaseKey = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use(::load)
}
val isCheckApp = project.hasProperty("checkApp")

// Google Play updates the app itself and does not allow it to install anything.
// -PforPlay=true leaves that permission out, and the app then offers no updates.
val isForPlay = project.hasProperty("forPlay") && project.property("forPlay") != "false"

android {
    namespace = "io.github.mvrk33.spendlight"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.mvrk33.spendlight"
        // Device checks erase keys, so they run as a separate app that cannot
        // touch real data: -PcheckApp=true
        if (isCheckApp) applicationIdSuffix = ".check"
        manifestPlaceholders["appLabel"] = if (isCheckApp) "Spendlight check" else "Spendlight"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    // A build for some kinds of phones still gets the small libraries of plugins
    // for all of them. The others would install it and could not start it.
    val asked = (project.findProperty("target-platform") as String?)?.split(",")
    packaging {
        jniLibs {
            for ((platform, folder) in mapOf(
                "android-arm" to "armeabi-v7a",
                "android-arm64" to "arm64-v8a",
                "android-x64" to "x86_64",
            )) {
                if (asked != null && platform !in asked) excludes += "lib/$folder/**"
            }
            excludes += "lib/x86/**"
            // Compressed, because most people download the file itself and not from a
            // store: the reader of receipts alone is 35 MB, and 11 like this.
            useLegacyPackaging = !isForPlay
        }
    }

    signingConfigs {
        if (!releaseKey.isEmpty) {
            create("release") {
                storeFile = file(releaseKey.getProperty("storeFile"))
                storePassword = releaseKey.getProperty("storePassword")
                keyAlias = releaseKey.getProperty("keyAlias")
                keyPassword = releaseKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (releaseKey.isEmpty || isCheckApp) "debug" else "release",
            )
        }
    }
}

androidComponents {
    onVariants { variant ->
        if (isForPlay) {
            variant.sources.manifests.addStaticManifestFile("src/forPlay/AndroidManifest.xml")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// These tests erase keys and uninstall the app they ran in.
tasks.matching { it.name.startsWith("connected") && it.name.endsWith("AndroidTest") }.configureEach {
    val isAllowed = isCheckApp
    doFirst {
        check(isAllowed) { "Add -PcheckApp=true, or this would remove the real app and its data." }
    }
}

dependencies {
    // The fingerprint prompt on older Android versions needs this theme.
    implementation("androidx.appcompat:appcompat:1.7.1")
    // Live notifications, see LiveSpending.kt.
    implementation("androidx.core:core:1.18.0")
    // Runs the two models that read a shared receipt, see PictureReader.kt.
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.32.0")
    // For what needs no phone. Android's own JSON is only an empty shell there.
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20250517")
    // Flutter's integration_test plugin fixes the runner at 1.3.0.
    androidTestImplementation("androidx.test:runner:1.3.0")
}
