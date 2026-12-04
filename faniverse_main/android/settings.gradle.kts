pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") version("4.4.4") apply false
    // END: FlutterFire Configuration
    // Must be >= the Kotlin version firebase-auth was compiled with.
    //
    // firebase_auth 6.7.0 pulls firebase-auth 24.2.0, which ships Kotlin 2.3.0
    // metadata. Kotlin metadata is not backwards-compatible, so an older
    // compiler fails with "Module was compiled with an incompatible version of
    // Kotlin. The binary version of its metadata is 2.3.0, expected version is
    // 2.1.0" at :firebase_auth:compileReleaseKotlin. Pinning 2.1.0 here made the
    // whole APK unbuildable, so this tracks what the SDK actually needs rather
    // than the Flutter template's starting value.
    id("org.jetbrains.kotlin.android") version "2.3.0" apply false
}

include(":app")
