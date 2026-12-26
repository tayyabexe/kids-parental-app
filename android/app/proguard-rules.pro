# Keep rules for release (R8). Flutter and most plugins ship consumer rules;
# these cover what is reached through reflection or JNI.

# Platform-channel code in this app.
-keep class com.kidscartoon.hub.kids_cartoon_hub.** { *; }

# Google Play Billing (in_app_purchase_android).
-keep class com.android.vending.billing.** { *; }
-keep class com.android.billingclient.** { *; }

# WorkManager workers created by class name (background_downloader).
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class com.bbflight.background_downloader.** { *; }

# SQLite (drift / sqlite3_flutter_libs) native bindings.
-keep class eu.simonbinder.** { *; }

# Kotlin serialization / coroutines metadata used by plugins.
-dontwarn kotlinx.**
-dontwarn org.jetbrains.annotations.**
-dontwarn com.google.android.play.core.**
