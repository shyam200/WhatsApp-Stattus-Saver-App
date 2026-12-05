package com.example.whats_app_status_saver.utils

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import java.io.File
import java.io.IOException

/**
 * Generates video thumbnails using the platform's [MediaMetadataRetriever].
 *
 * Replaces the third-party video_thumbnail plugin: the app only needs a single
 * frame from a local video file, written as a WebP image.
 */
object VideoThumbnailGenerator {

    /**
     * Writes a WebP thumbnail of the video at [videoPath] to [outputPath] and
     * returns [outputPath].
     *
     * @param maxSize longest side of the thumbnail in pixels; 0 keeps the
     *   video's original resolution.
     * @param quality WebP quality, 0-100.
     * @throws IOException if the video can't be read or the file can't be written.
     */
    @Throws(IOException::class)
    fun generate(videoPath: String, outputPath: String, maxSize: Int, quality: Int): String {
        val frame = extractFrame(videoPath, maxSize)
            ?: throw IOException("No frame could be extracted from $videoPath")
        try {
            val output = File(outputPath)
            output.parentFile?.mkdirs()
            // Write to a temp file and rename, so a half-written file is never
            // mistaken for a valid cached thumbnail.
            val temp = File(output.parentFile, "${output.name}.tmp")
            temp.outputStream().use { stream ->
                if (!frame.compress(webpFormat(), quality.coerceIn(0, 100), stream)) {
                    throw IOException("Failed to encode thumbnail for $videoPath")
                }
            }
            if (!temp.renameTo(output)) {
                temp.delete()
                throw IOException("Failed to write thumbnail to $outputPath")
            }
            return outputPath
        } finally {
            frame.recycle()
        }
    }

    /** Duration of the video at [videoPath] in milliseconds, or -1 if unknown. */
    fun durationMs(videoPath: String): Long {
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(videoPath)
            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: -1L
        } catch (e: RuntimeException) {
            -1L
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun extractFrame(videoPath: String, maxSize: Int): Bitmap? {
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(videoPath)
            // timeUs = -1 lets the platform pick a representative frame.
            val option = MediaMetadataRetriever.OPTION_CLOSEST_SYNC
            if (maxSize > 0 && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                // Decodes straight to the target size, avoiding a full-resolution bitmap.
                return retriever.getScaledFrameAtTime(-1, option, maxSize, maxSize)
            }
            val frame = retriever.getFrameAtTime(-1, option) ?: return null
            return if (maxSize > 0) scaleDown(frame, maxSize) else frame
        } catch (e: RuntimeException) {
            // setDataSource throws IllegalArgumentException/RuntimeException for
            // unreadable or unsupported files.
            throw IOException("Unable to read video $videoPath", e)
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun scaleDown(bitmap: Bitmap, maxSize: Int): Bitmap {
        val longest = maxOf(bitmap.width, bitmap.height)
        if (longest <= maxSize) return bitmap
        val scale = maxSize.toFloat() / longest
        val scaled = Bitmap.createScaledBitmap(
            bitmap,
            (bitmap.width * scale).toInt().coerceAtLeast(1),
            (bitmap.height * scale).toInt().coerceAtLeast(1),
            true
        )
        if (scaled !== bitmap) bitmap.recycle()
        return scaled
    }

    @Suppress("DEPRECATION") // CompressFormat.WEBP is only used below API 30.
    private fun webpFormat(): Bitmap.CompressFormat =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Bitmap.CompressFormat.WEBP_LOSSY
        } else {
            Bitmap.CompressFormat.WEBP
        }
}
