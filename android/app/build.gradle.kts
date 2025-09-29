plugins {
    id("com.android.application")
    id("kotlin-android")

    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")

    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.abhishek.ecotrack"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.abhishek.ecotrack"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
    }

 buildTypes {
        release {
            isMinifyEnabled = false  // Changed from true to false
            isShrinkResources = false  // Changed from true to false
            // Commented out proguard files temporarily
            // proguardFiles(
            //     getDefaultProguardFile("proguard-android-optimize.txt"),
            //     "proguard-rules.pro"
            // )
            signingConfig = signingConfigs.getByName("debug")
        }
        debug {
            // Enable Crashlytics for debug builds
            manifestPlaceholders["crashlyticsEnabled"] = true
            isDebuggable = true
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Update Firebase BoM to latest stable version
    implementation(platform("com.google.firebase:firebase-bom:32.2.3"))

    // Firebase products
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-storage")
    implementation("com.google.firebase:firebase-appcheck-playintegrity")
    implementation("com.google.firebase:firebase-appcheck-debug")
    implementation("com.google.firebase:firebase-crashlytics")

    // Add multidex support
    implementation("androidx.multidex:multidex:2.0.1")
    
    // Add Google Play Core to fix missing classes error
    implementation("com.google.android.play:core:1.10.3")
}