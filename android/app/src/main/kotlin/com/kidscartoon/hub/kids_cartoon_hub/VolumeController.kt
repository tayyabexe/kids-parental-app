package com.kidscartoon.hub.kids_cartoon_hub

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.database.ContentObserver
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.KeyEvent
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Media volume access and the parent's volume ceiling (VOLM-01..03).
 *
 * While a ceiling is set, every change of STREAM_MUSIC (hardware keys,
 * notification shade slider, Bluetooth) is clamped back to the ceiling, and
 * hardware volume keys are handled here so they never go above it.
 */
class VolumeController(
    private val context: Context,
    private val emit: (Map<String, Any?>) -> Unit,
) {
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val handler = Handler(Looper.getMainLooper())
    private var observer: ContentObserver? = null
    private var receiver: BroadcastReceiver? = null
    private var lastEmitted = -1

    var ceilingPercent: Int? = null
        private set

    private fun maxIndex(): Int = max(1, audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC))

    private fun currentIndex(): Int = audio.getStreamVolume(AudioManager.STREAM_MUSIC)

    /** Highest allowed index, or null when no ceiling is set. */
    private fun ceilingIndex(): Int? =
        ceilingPercent?.let { floor(maxIndex() * it / 100.0).toInt().coerceIn(0, maxIndex()) }

    fun fraction(): Double = currentIndex().toDouble() / maxIndex()

    fun setFraction(fraction: Double) {
        var index = (fraction.coerceIn(0.0, 1.0) * maxIndex()).roundToInt()
        ceilingIndex()?.let { index = min(index, it) }
        setIndex(index)
    }

    private fun setIndex(index: Int) {
        try {
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, index.coerceIn(0, maxIndex()), 0)
        } catch (e: SecurityException) {
            // Do Not Disturb can refuse volume changes; nothing to do.
        }
        emitVolume(force = true)
    }

    fun setCeiling(percent: Int?) {
        ceilingPercent = percent?.coerceIn(0, 100)
        if (ceilingPercent == null) {
            stopObserving()
        } else {
            clamp()
            startObserving()
        }
    }

    /** Pulls the volume back under the ceiling. */
    fun clamp() {
        val c = ceilingIndex() ?: return
        if (currentIndex() > c) setIndex(c)
    }

    /** Returns true when the key was consumed (only while a ceiling is set). */
    fun handleKey(event: KeyEvent): Boolean {
        val c = ceilingIndex() ?: return false
        val delta = when (event.keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP -> 1
            KeyEvent.KEYCODE_VOLUME_DOWN -> -1
            else -> return false
        }
        if (event.action == KeyEvent.ACTION_DOWN) {
            setIndex(min(c, max(0, currentIndex() + delta)))
        }
        return true
    }

    private fun emitVolume(force: Boolean = false) {
        val idx = currentIndex()
        if (!force && idx == lastEmitted) return
        lastEmitted = idx
        emit(mapOf("type" to "volume", "fraction" to idx.toDouble() / maxIndex()))
    }

    private fun onExternalChange() {
        clamp()
        emitVolume()
    }

    private fun startObserving() {
        if (observer == null) {
            val o = object : ContentObserver(handler) {
                override fun onChange(selfChange: Boolean) = onExternalChange()
            }
            context.contentResolver.registerContentObserver(Settings.System.CONTENT_URI, true, o)
            observer = o
        }
        if (receiver == null) {
            // Undocumented but widely sent; a second safety net next to the observer.
            val r = object : BroadcastReceiver() {
                override fun onReceive(c: Context?, intent: Intent?) = onExternalChange()
            }
            val filter = IntentFilter("android.media.VOLUME_CHANGED_ACTION")
            if (Build.VERSION.SDK_INT >= 33) {
                context.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                @Suppress("UnspecifiedRegisterReceiverFlag")
                context.registerReceiver(r, filter)
            }
            receiver = r
        }
    }

    private fun stopObserving() {
        observer?.let { context.contentResolver.unregisterContentObserver(it) }
        observer = null
        receiver?.let {
            try {
                context.unregisterReceiver(it)
            } catch (e: IllegalArgumentException) {
                // already unregistered
            }
        }
        receiver = null
    }

    fun dispose() = stopObserving()
}
