# R8 rules for release builds (see build.gradle.kts).
#
# The Go cores (sing-box "libbox", Xray "xraywrap") call back into Java / Kotlin BY NAME through JNI.
# R8 cannot see those calls, so everything the native side may touch is kept as it is.

# gomobile runtime + generated bindings
-keep class go.** { *; }
-keep class io.nekohasekai.** { *; }
-keep class xraywrap.** { *; }
-keepclasseswithmembernames class * { native <methods>; }

# the app's own native entry points (VpnService callbacks, platform interface, channels)
-keep class app.vpnclient.core.** { *; }
-keep class app.vpnclient.MainActivity { *; }

# readable crash reports (the Crashes screen shows stack traces)
-keepattributes SourceFile,LineNumberTable,*Annotation*,Signature,InnerClasses,EnclosingMethod
-renamesourcefileattribute SourceFile

-dontwarn go.**
-dontwarn io.nekohasekai.**
