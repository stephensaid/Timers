import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.Properties
import kotlin.math.PI
import kotlin.math.min
import kotlin.math.sin

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// With android/key.properties the build is the real app. Without it, it is a
// preview that installs next to the real one.
val keyFile = rootProject.file("key.properties")
val key = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }
val previewKey = rootProject.file("preview.jks")

// Draws the alarm: three beeps and a pause every second, in lengths of 1 to 10 s.
val alarmSounds = layout.buildDirectory.dir("generated/alarm/res")
val makeAlarmSounds by tasks.registering {
    val out = alarmSounds
    outputs.dir(out)
    doLast {
        val rate = 22050
        val second = ByteArray(rate * 2)
        for (start in listOf(0.0, 0.2, 0.4)) {
            val length = 0.14
            for (i in 0 until (length * rate).toInt()) {
                val t = i.toDouble() / rate
                val edge = min(1.0, min(t / 0.005, (length - t) / 0.01))
                val wave = sin(2 * PI * 1047 * t) + 0.5 * sin(2 * PI * 2093 * t) + 0.3 * sin(2 * PI * 3140 * t)
                val sample = (0.55 * edge * wave * 32767).toInt().coerceIn(-32768, 32767)
                val at = ((start * rate).toInt() + i) * 2
                second[at] = sample.toByte()
                second[at + 1] = (sample shr 8).toByte()
            }
        }
        val raw = out.get().dir("raw").asFile.apply { mkdirs() }
        for (seconds in 1..10) {
            val size = second.size * seconds
            val header = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN)
            header.put("RIFF".toByteArray()).putInt(36 + size).put("WAVEfmt ".toByteArray())
            header.putInt(16).putShort(1).putShort(1).putInt(rate).putInt(rate * 2).putShort(2).putShort(16)
            header.put("data".toByteArray()).putInt(size)
            raw.resolve("alarm_$seconds.wav").outputStream().use { file ->
                file.write(header.array())
                repeat(seconds) { file.write(second) }
            }
        }
    }
}
tasks.named("preBuild") { dependsOn(makeAlarmSounds) }

android {
    namespace = "com.ideasoft.timers"
    compileSdk = 37 // Needed by flutter_local_notifications
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets.getByName("main").res.srcDir(alarmSounds.get().asFile)

    defaultConfig {
        applicationId = "com.ideasoft.timers"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = if (keyFile.exists()) "Timers" else "Timers preview"
        if (!keyFile.exists()) applicationIdSuffix = ".preview"
    }

    signingConfigs {
        create("app") {
            if (keyFile.exists()) {
                storeFile = file(key.getProperty("storeFile"))
                storePassword = key.getProperty("storePassword")
                keyAlias = key.getProperty("keyAlias")
                keyPassword = key.getProperty("keyPassword")
            } else {
                storeFile = previewKey
                storePassword = "preview"
                keyAlias = "preview"
                keyPassword = "preview"
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (keyFile.exists() || previewKey.exists()) "app" else "debug")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
