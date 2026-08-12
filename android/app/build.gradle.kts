import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

// ============================================================
// KEYSTORE PROPERTIES
// ============================================================

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { input ->
        keystoreProperties.load(input)
    }
}

// Read values safely
val keyAliasValue = keystoreProperties.getProperty("keyAlias")
val keyPasswordValue = keystoreProperties.getProperty("keyPassword")
val storeFileValue = keystoreProperties.getProperty("storeFile")
val storePasswordValue = keystoreProperties.getProperty("storePassword")

val hasValidKeystore =
    !keyAliasValue.isNullOrBlank() &&
            !keyPasswordValue.isNullOrBlank() &&
            !storeFileValue.isNullOrBlank() &&
            !storePasswordValue.isNullOrBlank()

// ============================================================
// ANDROID
// ============================================================

android {

    namespace = "com.example.altroz"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // ========================================================
    // JAVA
    // ========================================================

    compileOptions {
        isCoreLibraryDesugaringEnabled = true

        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // ========================================================
    // DEFAULT CONFIG
    // ========================================================

    defaultConfig {

        applicationId = "com.altroz.hrm"

        minSdk = 24
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
    }

    // ========================================================
    // SIGNING CONFIG
    // ========================================================

    signingConfigs {

        if (hasValidKeystore) {

            create("release") {

                keyAlias = keyAliasValue
                keyPassword = keyPasswordValue

                storeFile = file(storeFileValue)

                storePassword = storePasswordValue
            }
        }
    }

    // ========================================================
    // BUILD TYPES
    // ========================================================

    buildTypes {

        // ----------------------------------------------------
        // DEBUG
        // ----------------------------------------------------

        debug {
            // No release keystore required.
            // flutter run uses this configuration.
        }

        // ----------------------------------------------------
        // RELEASE
        // ----------------------------------------------------

        release {

            if (hasValidKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }

            isMinifyEnabled = false
            isShrinkResources = false

            proguardFiles(
                getDefaultProguardFile(
                    "proguard-android-optimize.txt"
                ),
                "proguard-rules.pro"
            )
        }
    }
}

// ============================================================
// KOTLIN
// ============================================================

kotlin {
    compilerOptions {
        jvmTarget.set(
            org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
        )
    }
}

// ============================================================
// FLUTTER
// ============================================================

flutter {
    source = "../.."
}

// ============================================================
// DEPENDENCIES
// ============================================================

dependencies {

    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.0.3"
    )
}

// ============================================================
// ANDROID STUDIO / KOTLIN SYNC WORKAROUND
// ============================================================

tasks.register("prepareKotlinBuildScriptModel") {
}