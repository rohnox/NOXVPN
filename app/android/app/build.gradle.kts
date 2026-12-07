import java.security.MessageDigest
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Pre-build check: the brand folder must have been applied (app/tool/apply_brand.dart). The generator writes a stamp
// with the SHA-256 of every file in brand/ (README.md excluded: relative path, 0, bytes, 0, sorted by path); the stamp
// must match the brand folder as it is now. This is the same value tool/apply_brand.dart computes.
val brandDir = rootProject.file("../../brand")
val brandStamp = rootProject.file("brand.stamp")
check(brandStamp.exists() && rootProject.file("brand.properties").exists()) {
    "\n\nThe brand has not been applied yet.\n" +
        "Run:  cd app && dart run tool/apply_brand.dart      (Windows: powershell -File tools\\apply-brand.ps1)\n"
}
run {
    val root = brandDir.canonicalFile
    val digest = MessageDigest.getInstance("SHA-256")
    root.walkTopDown().filter { it.isFile }
        .map { it.relativeTo(root).invariantSeparatorsPath to it }
        .filter { it.first != "README.md" }
        .sortedBy { it.first }
        .forEach { (rel, f) ->
            digest.update(rel.toByteArray(Charsets.UTF_8)); digest.update(0)
            digest.update(f.readBytes()); digest.update(0)
        }
    val now = digest.digest().joinToString("") { "%02x".format(it) }
    check(brandStamp.readText().trim() == now) {
        "\n\nThe brand folder changed after the brand was applied.\n" +
            "Run:  cd app && dart run tool/apply_brand.dart      (Windows: powershell -File tools\\apply-brand.ps1)\n"
    }
}

// applicationId comes from brand/brand.yaml (generated into android/brand.properties by tool/apply_brand.dart).
val brand = Properties().apply {
    rootProject.file("brand.properties").inputStream().use { load(it) }
}

// The OpenVPN 3 engine (libovpnengine.so, arm64-v8a) is compiled into the APK ONLY when it is switched on:
//   * brand/brand.yaml  openvpn_enabled: true   (-> brand.properties openvpnEnabled=true), or
//   * env OPENVPN_ENGINE=1                       (tools/build-apk.ps1 -OpenVpn: a test build)
// With the flag off nothing native is added and the APK is exactly what it was before the engine existed.
// The third-party sources are read from NATIVE_DEPS (built by tools/build-ovpn3-deps.ps1), never downloaded here.
val openvpnEngine = brand.getProperty("openvpnEnabled") == "true" || System.getenv("OPENVPN_ENGINE") == "1"
val nativeDeps = (System.getenv("NATIVE_DEPS") ?: "").replace('\\', '/')
check(!openvpnEngine || nativeDeps.isNotEmpty()) {
    "The OpenVPN engine is switched on but NATIVE_DEPS is not set (the folder built by tools/build-ovpn3-deps.ps1)."
}

// Release signing: the key lives OUTSIDE the repository.
//   local:  file given by env ANDROID_SIGNING_PROPS (tools/build-apk.ps1 sets it)
//   CI:     the workflow writes the same properties file from GitHub secrets
// Without it, release builds fall back to the debug key (fine for test APKs, never for public ones).
val signingProps = Properties().apply {
    val path = System.getenv("ANDROID_SIGNING_PROPS")
    if (!path.isNullOrBlank() && file(path).exists()) file(path).inputStream().use { load(it) }
    // The GitHub workflow passes the key through the environment (nothing is written to disk but the key file itself).
    System.getenv("ANDROID_KEYSTORE_FILE")?.takeIf { it.isNotBlank() && file(it).exists() }?.let { setProperty("storeFile", it) }
    System.getenv("ANDROID_KEYSTORE_PASSWORD")?.takeIf { it.isNotEmpty() }?.let { setProperty("storePassword", it) }
    System.getenv("ANDROID_KEY_ALIAS")?.takeIf { it.isNotEmpty() }?.let { setProperty("keyAlias", it) }
    System.getenv("ANDROID_KEY_PASSWORD")?.takeIf { it.isNotEmpty() }?.let { setProperty("keyPassword", it) }
}
if (signingProps.getProperty("storeFile") == null) {
    logger.warn(
        "WARNING: no release signing key (ANDROID_SIGNING_PROPS). Release APKs are signed with the DEBUG key: " +
            "test builds only, never publish them.",
    )
}

android {
    namespace = "app.vpnclient"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion   // 28.2.13676358, required by the Flutter Gradle plugin

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = brand.getProperty("applicationId")
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Release APKs are universal (armeabi-v7a, arm64-v8a, x86_64) built with
        // --target-platform android-arm,android-arm64,android-x64 (tools/build-apk.ps1).
        if (openvpnEngine) {
            externalNativeBuild {
                cmake {
                    // arm64-v8a is the only shipped ABI; OVPN_ABIS=x86_64 builds the emulator test variant
                    abiFilters.addAll((System.getenv("OVPN_ABIS") ?: "arm64-v8a").split(','))
                    arguments("-DNATIVE_DEPS=$nativeDeps", "-DANDROID_STL=c++_static")
                }
            }
        }
    }

    if (openvpnEngine) {
        externalNativeBuild {
            cmake {
                path = file("src/main/cpp/CMakeLists.txt")
                version = "3.22.1"
            }
        }
    }

    // Compressed native libraries: much smaller APK to download (the core is ~60 MB uncompressed).
    packaging {
        jniLibs { useLegacyPackaging = true }
    }

    signingConfigs {
        if (signingProps.getProperty("storeFile") != null) {
            create("release") {
                storeFile = file(signingProps.getProperty("storeFile"))
                storePassword = signingProps.getProperty("storePassword")
                keyAlias = signingProps.getProperty("keyAlias")
                keyPassword = signingProps.getProperty("keyPassword")
                enableV2Signing = true
                enableV3Signing = true
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            // R8 + resource shrinking, stated here (Flutter turns them on by default; this makes it explicit
            // and keeps the JNI entry points of the Go cores safe, see proguard-rules.pro).
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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
    // sing-box core, built by tools/build-core.ps1 (see libs/libbox.aar.sha256 for version and tags)
    implementation(files("libs/libbox.aar"))
    implementation("androidx.annotation:annotation:1.9.1")
    implementation("androidx.core:core:1.13.1")

    // JVM unit tests of the pure Kotlin rules (notification text, widget state): gradlew :app:testDebugUnitTest
    testImplementation("junit:junit:4.13.2")
}
