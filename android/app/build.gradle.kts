import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kalıcı imza bilgisi depoya girmeyen android/key.properties dosyasından okunur.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) keyPropertiesFile.inputStream().use { load(it) }
}
val missingKeyProperties = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    .filter { keyProperties.getProperty(it).isNullOrBlank() }

android {
    namespace = "com.mmc.dailyfocus"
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
        // Kalıcı kimlik: değişirse Android ayrı uygulama sayar, veriler taşınmaz.
        applicationId = "com.mmc.dailyfocus"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "DailyFocus"
    }

    signingConfigs {
        if (missingKeyProperties.isEmpty()) {
            create("release") {
                storeFile = rootProject.file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            // Geliştirme sürümü, kullanılan uygulamanın yanına kurulur; verisine dokunmaz.
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "DailyFocus Dev"
        }
        release {
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

// Debug anahtarına sessizce düşmek, sonradan güncellenemeyen bir kurulum üretirdi.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any {
        it.project == project && Regex("(assemble|bundle|package|sign)Release.*").matches(it.name)
    }
    if (buildsRelease && missingKeyProperties.isNotEmpty()) {
        throw GradleException(
            "Release imzası ayarlı değil: ${keyPropertiesFile.path} içinde eksik alanlar: " +
                "${missingKeyProperties.joinToString()}. Release, debug anahtarıyla imzalanmaz."
        )
    }
}

flutter {
    source = "../.."
}
