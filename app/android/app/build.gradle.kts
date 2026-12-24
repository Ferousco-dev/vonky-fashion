plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.vonky.vonky_measure"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.vonky.vonky_measure"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // The owner's upload key, handed in by the build. Its file and passwords
    // are never in the project: they come from the build's secrets.
    val keyFile = System.getenv("VONKY_KEYSTORE")
    signingConfigs {
        if (!keyFile.isNullOrEmpty()) {
            create("upload") {
                storeFile = file(keyFile)
                storePassword = System.getenv("VONKY_STORE_PASSWORD")
                keyAlias = System.getenv("VONKY_KEY_ALIAS")
                keyPassword = System.getenv("VONKY_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Without the key (a build on a developer's own computer) the
            // throwaway debug key is used, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName(
                if (keyFile.isNullOrEmpty()) "debug" else "upload",
            )
        }
    }
}

flutter {
    source = "../.."
}
