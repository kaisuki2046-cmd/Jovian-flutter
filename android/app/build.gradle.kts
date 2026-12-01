import java.net.URI
import java.util.Base64

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val synastryOrigin = (findProperty("dart-defines") as String?)
    ?.split(',')
    ?.firstNotNullOfOrNull { encoded ->
        String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
            .takeIf { it.startsWith("SYNASTRY_INVITE_PUBLIC_ORIGIN=") }
            ?.substringAfter('=')
            ?.takeIf { it.isNotBlank() }
    }
    ?.let { value ->
        val uri = URI(value)
        require(uri.scheme == "https" && !uri.host.isNullOrBlank() && uri.userInfo == null &&
            (uri.path.isEmpty() || uri.path == "/") && uri.query == null && uri.fragment == null &&
            uri.port in listOf(-1, 443)) { "SYNASTRY_INVITE_PUBLIC_ORIGIN must be an HTTPS origin" }
        URI("https", uri.host.lowercase(), null, null).toString()
    }

android {
    namespace = "com.jovian.preview"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    buildFeatures.buildConfig = true

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.jovian.preview"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["synastryInviteHost"] =
            synastryOrigin?.let { URI(it).host } ?: "synastry-invite.disabled.invalid"
        buildConfigField("String", "SYNASTRY_INVITE_ORIGIN", "\"${synastryOrigin.orEmpty()}\"")
    }

    buildTypes {
        getByName("debug") {
            applicationIdSuffix = ".dev"
        }
    }
}

flutter {
    source = "../.."
}
