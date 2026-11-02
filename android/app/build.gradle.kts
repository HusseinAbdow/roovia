import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
        // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
        id("com.google.gms.google-services")
}

gradle.taskGraph.whenReady {
    val encodedDefines = providers.gradleProperty("dart-defines").orNull
    val configuredEnvironment = if (encodedDefines.isNullOrBlank()) {
        "staging"
    } else {
        encodedDefines.split(',')
            .map { String(Base64.getDecoder().decode(it)) }
            .firstOrNull { it.startsWith("FIREBASE_ENV=") }
            ?.substringAfter('=')
            ?.trim()
            ?.lowercase()
            ?.takeIf { it.isNotEmpty() }
            ?: "staging"
    }

    val flavoredBuildTask = Regex("""^(?:assemble|bundle)(Staging|Production)(?:Debug|Release|Profile)$""")
    val requestedFlavors = allTasks.mapNotNull { task ->
        flavoredBuildTask.find(task.name)?.groupValues?.get(1)?.lowercase()
    }.toSet()

    requestedFlavors.forEach { flavor ->
        if (configuredEnvironment != flavor) {
            throw GradleException(
                "FIREBASE_ENV=$configuredEnvironment does not match Android flavor '$flavor'. " +
                    "Use --flavor $flavor --dart-define=FIREBASE_ENV=$flavor."
            )
        }
    }
}

android {
    namespace = "com.roovia.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.roovia.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"

    productFlavors {
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "Roovia Staging")
        }
        create("production") {
            dimension = "environment"
            resValue("string", "app_name", "Roovia")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
