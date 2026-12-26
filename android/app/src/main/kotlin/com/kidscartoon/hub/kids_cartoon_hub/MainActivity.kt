package com.kidscartoon.hub.kids_cartoon_hub

import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Hosts Flutter and the `com.kidscartoon.hub/native` bridge. See
 * lib/core/native/native_bridge.dart for the Dart side and method list.
 */
class MainActivity : FlutterActivity() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val io: ExecutorService = Executors.newSingleThreadExecutor()
    private var eventSink: EventChannel.EventSink? = null

    private lateinit var volume: VolumeController
    private lateinit var kiosk: KioskController
    private lateinit var focus: AudioFocusController

    private fun emit(event: Map<String, Any?>) {
        mainHandler.post { eventSink?.success(event) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        volume = VolumeController(applicationContext, ::emit)
        kiosk = KioskController(this)
        focus = AudioFocusController(applicationContext, ::emit)

        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(::onMethodCall)
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPlatformVersion" ->
                result.success("Android ${android.os.Build.VERSION.RELEASE} (API ${android.os.Build.VERSION.SDK_INT})")
            "getMediaVolume" -> result.success(volume.fraction())
            "setMediaVolume" -> {
                volume.setFraction(call.argument<Double>("fraction") ?: 0.0)
                result.success(null)
            }
            "setVolumeCeiling" -> {
                volume.setCeiling(call.argument<Int>("percent"))
                result.success(null)
            }
            "elapsedRealtime" -> result.success(SystemClock.elapsedRealtime())
            "bootCount" -> result.success(
                try {
                    Settings.Global.getInt(contentResolver, Settings.Global.BOOT_COUNT)
                } catch (e: Settings.SettingNotFoundException) {
                    null
                },
            )
            "enterKidsMode" -> {
                kiosk.enter(call.argument<Boolean>("keepScreenOn") ?: true)
                result.success(null)
            }
            "exitKidsMode" -> {
                kiosk.exit()
                result.success(null)
            }
            "getKioskCapabilities" -> result.success(kiosk.capabilities())
            "startLockTask" -> {
                val started = kiosk.startLockTask()
                if (started) emit(mapOf("type" to "lockTask", "active" to true))
                result.success(started)
            }
            "stopLockTask" -> {
                kiosk.stopLockTask()
                emit(mapOf("type" to "lockTask", "active" to false))
                result.success(null)
            }
            "openBatterySettings" -> result.success(kiosk.openBatterySettings())
            "requestAudioFocus" -> result.success(focus.request())
            "abandonAudioFocus" -> {
                focus.abandon()
                result.success(null)
            }
            "getStorageSpace" -> {
                val path = call.argument<String>("path") ?: filesDir.path
                background(result) { MediaTools.storageSpace(path) }
            }
            "generateThumbnail" -> {
                val path = call.argument<String>("path")
                val out = call.argument<String>("outPath")
                if (path == null || out == null) {
                    result.error("bad_args", "path and outPath are required", null)
                    return
                }
                val at = call.argument<Double>("atFraction") ?: 0.1
                val maxWidth = call.argument<Int>("maxWidth") ?: 640
                background(result) { MediaTools.thumbnail(path, out, at, maxWidth) }
            }
            "getVideoDurationMs" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("bad_args", "path is required", null)
                    return
                }
                background(result) { MediaTools.durationMs(path) }
            }
            else -> result.notImplemented()
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        io.execute {
            val value = try {
                work()
            } catch (e: Exception) {
                null
            }
            mainHandler.post { result.success(value) }
        }
    }

    /** Volume keys are clamped to the parent's ceiling while it is set. */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (::volume.isInitialized && volume.handleKey(event)) return true
        return super.dispatchKeyEvent(event)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!::kiosk.isInitialized) return
        if (hasFocus) kiosk.applyImmersive()
        emit(mapOf("type" to "windowFocus", "hasFocus" to hasFocus))
    }

    override fun onResume() {
        super.onResume()
        if (::volume.isInitialized) volume.clamp()
    }

    override fun onDestroy() {
        if (::volume.isInitialized) volume.dispose()
        if (::focus.isInitialized) focus.abandon()
        io.shutdown()
        super.onDestroy()
    }

    companion object {
        const val METHOD_CHANNEL = "com.kidscartoon.hub/native"
        const val EVENT_CHANNEL = "com.kidscartoon.hub/events"
    }
}
