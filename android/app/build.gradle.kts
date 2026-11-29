plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    val stagingApk = providers.environmentVariable("LAURUM_STAGING_APK").orNull == "1"
    val stagingKeystore = providers.environmentVariable("LAURUM_STAGING_KEYSTORE").orNull
    val stagingKeyPassword = providers.environmentVariable("LAURUM_STAGING_KEY_PASSWORD").orNull
    namespace = "com.cashier.laurum"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.cashier.laurum"
        manifestPlaceholders["laurumAuthScheme"] = "laurum"
        manifestPlaceholders["laurumAppLabel"] = "Laurum"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (stagingApk) {
        signingConfigs.create("staging") {
            storeFile = stagingKeystore?.let { file(it) }
            storePassword = stagingKeyPassword
            keyAlias = "laurum-staging"
            keyPassword = stagingKeyPassword
        }
    }
    buildTypes {
        debug {
            if (stagingApk) {
                applicationIdSuffix = ".staging"
                manifestPlaceholders["laurumAuthScheme"] = "laurum-staging"
                manifestPlaceholders["laurumAppLabel"] = "Laurum Staging"
            }
        }
        release {
            if (stagingApk) {
                applicationIdSuffix = ".staging.beta"
                manifestPlaceholders["laurumAuthScheme"] = "laurum-staging-beta"
                manifestPlaceholders["laurumAppLabel"] = "Laurum Staging Beta"
            }
            signingConfig = signingConfigs.getByName(if (stagingApk) "staging" else "debug")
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
