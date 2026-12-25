plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.stockpilot.app"
    // flutter_local_notifications 23.x requires compileSdk 37.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required for flutter_local_notifications (java.time desugaring).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.stockpilot.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Build environments (each config lives in lib/core/config/environments/):
    //   flutter run --flavor development  (com.stockpilot.app.dev, "StockPilot Dev")
    //   flutter run --flavor qa           (com.stockpilot.app.test, "StockPilot Test")
    //   flutter run --flavor production   (com.stockpilot.app, "StockPilot")
    // Flutter forwards the picked flavor as FLUTTER_APP_FLAVOR, which selects
    // the matching AppEnvironment unless --dart-define=APP_ENV overrides it.
    flavorDimensions += "environment"
    productFlavors {
        create("development") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appLabel"] = "StockPilot Dev"
        }
        create("qa") {
            dimension = "environment"
            applicationIdSuffix = ".test"
            versionNameSuffix = "-test"
            manifestPlaceholders["appLabel"] = "StockPilot Test"
        }
        create("production") {
            dimension = "environment"
            manifestPlaceholders["appLabel"] = "StockPilot"
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
