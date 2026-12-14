import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key (DECISIONS.md, point 2), never versioned. On a developer's computer,
// key.properties names the keystore and the file holding its password; in GitHub Actions,
// the environment gives them. Without either, release builds are signed with the debug key:
// enough for the CI APKs, never for an APK people download.
val keyProperties =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }
val releaseStoreFile: String? =
    keyProperties.getProperty("storeFile") ?: System.getenv("SCREEN_ONE_KEYSTORE_FILE")
val releasePassword: String? =
    keyProperties.getProperty("passwordFile")?.let { file(it).readText().trim() }
        ?: System.getenv("SCREEN_ONE_KEYSTORE_PASSWORD")

// Flutter packages its own libraries only for the ABIs asked for (--target-platform), but a
// plugin may bring one for every ABI: with an x86_64 library and no Flutter beside it, an
// Intel device would pick x86_64 and the app would not start. Only the ABIs asked for are
// packaged; x86, which Flutter does not support, never is.
val flutterAbis = mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64")
val targetPlatforms: List<String>? =
    (findProperty("target-platform") as String?)?.split(",")?.map { it.trim() }

android {
    namespace = "org.screenone.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Final once published in the stores (DECISIONS.md, step 1).
        applicationId = "org.screenone.app"
        // Android 7.0: the floor of Flutter and of the encrypted storage (DECISIONS.md, point 9).
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        jniLibs {
            excludes += "**/x86/**"
            if (targetPlatforms != null) {
                flutterAbis.filterKeys { it !in targetPlatforms }.values.forEach { abi ->
                    excludes += "**/$abi/**"
                }
            }
        }
    }

    signingConfigs {
        if (releaseStoreFile != null && releasePassword != null) {
            create("release") {
                storeFile = file(releaseStoreFile)
                storePassword = releasePassword
                keyAlias = "screen-one"
                keyPassword = releasePassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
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
