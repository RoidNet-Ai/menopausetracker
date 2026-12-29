-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }
# WorkManager/Room init via androidx.startup before Flutter; AdMob pulls
# androidx.work. R8 full mode strips Room WorkDatabase_Impl (reflective),
# release dies on open. Keep them (fleet lesson securityplusprep).
-keep class androidx.work.** { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keepclasseswithmembernames class * { @androidx.room.* <methods>; }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
-keep class com.revenuecat.** { *; }
-dontwarn com.revenuecat.**
