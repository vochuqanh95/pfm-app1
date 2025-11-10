plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")   // + Firebase plugin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.pfm.app1"             // khớp package
    compileSdk = 35
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Dùng Java 17 cho AGP 8+
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }

    defaultConfig {
        applicationId = "com.pfm.app1"     // PHẢI trùng khi flutterfire configure
        minSdk = 23                        // Firebase cần >= 23
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter { source = "../.." }
