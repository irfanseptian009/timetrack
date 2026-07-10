# Keep rules for release (R8) builds. Covers the Flutter engine plus every native
# Android plugin this app ships with, so minifyEnabled/shrinkResources don't strip
# code those SDKs reach via reflection or JNI.

# Flutter engine / generated plugin registrant
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Google Mobile Ads (AdMob) — Google's own recommended keep rules
-keep public class com.google.android.gms.ads.** {
   public *;
}
-keep public class com.google.ads.** {
   public *;
}

# Play Core is an optional Flutter engine dependency (deferred components /
# in-app updates). This app doesn't use either, but the engine still references
# the classes; silence the resulting R8 warnings instead of failing the build.
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# flutter_local_notifications
-keep class com.dexterous.** { *; }

# geolocator / Play services location
-keep class com.google.android.gms.location.** { *; }

# Parcelable CREATOR fields (Android reflection expects these to survive)
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Enum valueOf/values used by reflection in a few plugins
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
