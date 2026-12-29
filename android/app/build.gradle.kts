import java.net.URI
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

if (file("google-services.json").isFile) {
    apply(plugin = "com.google.gms.google-services")
}

val signingFile = rootProject.file("key.properties")
val releaseKeys = Properties().apply {
    if (signingFile.isFile) signingFile.inputStream().use { load(it) }
}
val hasReleaseKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    .all { !releaseKeys.getProperty(it).isNullOrBlank() }

val defines = providers.gradleProperty("dart-defines").orNull.orEmpty()
    .split(",").filter(String::isNotBlank).map {
        String(Base64.getDecoder().decode(it), Charsets.UTF_8)
    }
val api = defines.lastOrNull { it.startsWith("API_BASE_URL=") }
    ?.substringAfter("=")?.trimEnd('/')?.let { URI(it) }
    ?: URI("https://playzo.mutasemjaber.online/api/v1")

android {
    namespace = "com.playzo.mutasem"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.playzo.mutasem"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["linksHost"] = api.host ?: "example.invalid"
        manifestPlaceholders["linksPath"] = (api.path?.removeSuffix("/api/v1") ?: "") + "/s/"
    }

    val releaseSigning = signingConfigs.create("release") {
        storeFile = releaseKeys.getProperty("storeFile")?.let { rootProject.file(it) }
        storePassword = releaseKeys.getProperty("storePassword")
        keyAlias = releaseKeys.getProperty("keyAlias")
        keyPassword = releaseKeys.getProperty("keyPassword")
    }

    buildTypes {
        // CI can still build debug APKs without the private upload key.
        configureEach {
            if (hasReleaseKeys) signingConfig = releaseSigning
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

val verifyRelease = tasks.register("verifyPlayzoRelease") {
    val validApi = api.scheme == "https" && !api.host.isNullOrBlank() &&
        api.host !in setOf("localhost", "127.0.0.1", "10.0.2.2", "example.invalid", "[::1]") &&
        api.path.endsWith("/api/v1") && api.userInfo == null && api.query == null && api.fragment == null
    doLast {
        check(validApi) { "Set --dart-define=API_BASE_URL=https://your-host/api/v1 for release." }
        check(hasReleaseKeys) { "Release requires the Playzo upload key. See android/key.properties.example." }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach { dependsOn(verifyRelease) }

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Use the same messaging SDK version selected by FlutterFire.
dependencies {
    val firebaseBom = rootProject.project(":firebase_core").property("FirebaseSDKVersion")
    implementation(platform("com.google.firebase:firebase-bom:$firebaseBom"))
    implementation("com.google.firebase:firebase-messaging")
}
