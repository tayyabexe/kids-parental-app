package com.kidscartoon.hub.kids_cartoon_hub

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.StatFs
import java.io.File
import java.io.FileOutputStream

/** Thumbnails, duration and free space (CONT-04, DOWN-05). Blocking: call
 *  from a background thread. */
object MediaTools {
    fun durationMs(path: String): Long? {
        val mmr = MediaMetadataRetriever()
        return try {
            mmr.setDataSource(path)
            mmr.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
        } catch (e: Exception) {
            null
        } finally {
            try {
                mmr.release()
            } catch (e: Exception) {
                // ignore
            }
        }
    }

    fun thumbnail(path: String, outPath: String, atFraction: Double, maxWidth: Int): Boolean {
        val mmr = MediaMetadataRetriever()
        var bitmap: Bitmap? = null
        try {
            mmr.setDataSource(path)
            val duration = mmr.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: 0L
            val timeUs = (duration * atFraction.coerceIn(0.0, 1.0) * 1000).toLong()
            val width = mmr.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
                ?.toIntOrNull() ?: 0
            val height = mmr.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
                ?.toIntOrNull() ?: 0
            bitmap = if (Build.VERSION.SDK_INT >= 27 && width > maxWidth && height > 0) {
                val h = (height.toLong() * maxWidth / width).toInt().coerceAtLeast(1)
                mmr.getScaledFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, maxWidth, h)
            } else {
                mmr.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
            }
            if (bitmap == null) bitmap = mmr.frameAtTime
            val frame = bitmap ?: return false
            val scaled = if (frame.width > maxWidth) {
                val h = (frame.height.toLong() * maxWidth / frame.width).toInt().coerceAtLeast(1)
                Bitmap.createScaledBitmap(frame, maxWidth, h, true)
            } else {
                frame
            }
            val out = File(outPath)
            out.parentFile?.mkdirs()
            FileOutputStream(out).use { scaled.compress(Bitmap.CompressFormat.JPEG, 85, it) }
            if (scaled !== frame) scaled.recycle()
            return true
        } catch (e: Exception) {
            return false
        } finally {
            bitmap?.recycle()
            try {
                mmr.release()
            } catch (e: Exception) {
                // ignore
            }
        }
    }

    fun storageSpace(path: String): Map<String, Long>? = try {
        var dir = File(path)
        while (!dir.exists() && dir.parentFile != null) dir = dir.parentFile!!
        val stat = StatFs(dir.path)
        mapOf("free" to stat.availableBytes, "total" to stat.totalBytes)
    } catch (e: Exception) {
        null
    }
}
