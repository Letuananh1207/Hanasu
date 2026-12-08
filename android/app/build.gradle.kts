import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// App Hanasu Demo (docs/tasks/2026-12-08-che-do-thu-nghiem.md): build với `--dart-define=HANASU_DEMO=true` → id
// `com.hanasu.app.demo`, tên "Hanasu Demo", cài song song app thật. Flutter truyền dart-define sang đây dạng base64.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.filter { it.isNotEmpty() }
        ?.map { String(Base64.getDecoder().decode(it), Charsets.UTF_8) }
        ?.mapNotNull { d -> d.indexOf('=').takeIf { it > 0 }?.let { d.substring(0, it) to d.substring(it + 1) } }
        ?.toMap()
        ?: emptyMap()
val isDemo = dartDefines["HANASU_DEMO"] == "true"

android {
    namespace = "com.hanasu.hanasu"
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
        applicationId = if (isDemo) "com.hanasu.app.demo" else "com.hanasu.app"
        resValue("string", "app_name", if (isDemo) "Hanasu Demo" else "Hanasu")
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        resources {
            // kuromoji-core và kuromoji-ipadic cùng có các file này (giấy phép Apache 2.0 / IPADIC) — giữ một bản.
            pickFirsts += listOf("META-INF/CONTRIBUTORS.md", "META-INF/LICENSE.md", "META-INF/NOTICE.md")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles("proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Tách từ tiếng Nhật cho so từ đích (R-CHAM-3). Apache 2.0; từ điển IPADIC nằm trong jar (~13 MB).
    implementation("com.atilika.kuromoji:kuromoji-ipadic:0.9.0")
}
