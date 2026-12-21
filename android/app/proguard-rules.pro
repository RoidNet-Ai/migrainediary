# Reflective surfaces R8 must not strip.
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class com.google.android.gms.ads.** { *; }
-keep class com.revenuecat.** { *; }
-dontwarn com.google.android.gms.ads.**
