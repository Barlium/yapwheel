package app.yapwheel.controller

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Mono, 16 bit, little endian. */
class DecodedAudio(val rate: Int, val pcm: ByteArray)

/** [code] is a name of the Dart enum `WavProblem`. */
class DecodeException(val code: String) : Exception(code)

/** Turns one audio file into samples with the decoders of the phone. */
class AudioFileDecoder(
    private val path: String,
    private val maxMs: Long,
    private val onProgress: (Double) -> Unit,
) {
    @Volatile
    var isCancelled = false

    private val pcm = ByteArrayOutputStream()
    private var rate = 0
    private var channels = 0
    private var isFloat = false
    private var frames = 0L
    private var durationMs = 0L

    /** Null when cancelled. Blocks, so never call it on the main thread. */
    fun decode(): DecodedAudio? {
        val extractor = MediaExtractor()
        try {
            val format = openTrack(extractor)
            val codec = createCodec(format)
            try {
                codec.start()
                run(extractor, codec)
            } finally {
                codec.release()
            }
        } catch (_: IllegalStateException) {
            // Also every MediaCodec.CodecException.
            throw DecodeException("broken")
        } finally {
            extractor.release()
        }
        if (isCancelled) return null
        if (frames == 0L) throw DecodeException("empty")
        return DecodedAudio(rate, limited())
    }

    private fun openTrack(extractor: MediaExtractor): MediaFormat {
        try {
            extractor.setDataSource(path)
        } catch (_: IOException) {
            throw DecodeException("unsupported")
        }
        for (track in 0 until extractor.trackCount) {
            val format = extractor.getTrackFormat(track)
            if (format.getString(MediaFormat.KEY_MIME)?.startsWith("audio/") != true) continue
            extractor.selectTrack(track)
            if (format.containsKey(MediaFormat.KEY_DURATION)) {
                durationMs = format.getLong(MediaFormat.KEY_DURATION) / 1000
            }
            return format
        }
        throw DecodeException("unsupported")
    }

    private fun createCodec(format: MediaFormat): MediaCodec {
        // Some files come in larger blocks than the decoder makes room for.
        val key = MediaFormat.KEY_MAX_INPUT_SIZE
        val size = if (format.containsKey(key)) format.getInteger(key) else 0
        format.setInteger(key, maxOf(size, INPUT_BYTES))
        var codec: MediaCodec? = null
        try {
            codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec.configure(format, null, null, 0)
            return codec
        } catch (error: Exception) {
            codec?.release()
            when (error) {
                is IOException, is IllegalArgumentException, is IllegalStateException ->
                    throw DecodeException("unsupported")
                else -> throw error
            }
        }
    }

    private fun run(extractor: MediaExtractor, codec: MediaCodec) {
        val info = MediaCodec.BufferInfo()
        var hasInput = true
        while (!isCancelled) {
            if (hasInput) hasInput = feed(extractor, codec)
            val index = codec.dequeueOutputBuffer(info, WAIT_US)
            if (index < 0) continue
            if (info.size > 0) {
                readFormat(codec.getOutputFormat(index))
                val buffer = codec.getOutputBuffer(index)!!
                buffer.position(info.offset).limit(info.offset + info.size)
                append(buffer.slice().order(ByteOrder.nativeOrder()))
                if (frames * 1000 > (maxMs + TOLERANCE_MS) * rate) throw DecodeException("tooLong")
                if (durationMs > 0) onProgress(frames * 1000.0 / rate / durationMs)
            }
            codec.releaseOutputBuffer(index, false)
            if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
        }
    }

    /** False after the last piece of the file. */
    private fun feed(extractor: MediaExtractor, codec: MediaCodec): Boolean {
        val index = codec.dequeueInputBuffer(WAIT_US)
        if (index < 0) return true
        val size = extractor.readSampleData(codec.getInputBuffer(index)!!, 0)
        if (size < 0) {
            codec.queueInputBuffer(index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
            return false
        }
        codec.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
        extractor.advance()
        return true
    }

    private fun readFormat(format: MediaFormat) {
        val nextRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        // Two rates in one file would play at the wrong speed.
        if (frames > 0 && nextRate != rate) throw DecodeException("unsupported")
        rate = nextRate
        channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        val encoding = if (format.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
            format.getInteger(MediaFormat.KEY_PCM_ENCODING)
        } else {
            AudioFormat.ENCODING_PCM_16BIT
        }
        isFloat = encoding == AudioFormat.ENCODING_PCM_FLOAT
        if (!isFloat && encoding != AudioFormat.ENCODING_PCM_16BIT) {
            throw DecodeException("unsupported")
        }
    }

    /** Mixes all channels into one. */
    private fun append(buffer: ByteBuffer) {
        val count = buffer.remaining() / (if (isFloat) 4 else 2) / channels
        val mono = ByteArray(count * 2)
        for (frame in 0 until count) {
            var sum = 0f
            repeat(channels) {
                sum += if (isFloat) buffer.getFloat() * 32767 else buffer.getShort().toFloat()
            }
            val sample = (sum / channels).toInt().coerceIn(-32768, 32767)
            mono[frame * 2] = sample.toByte()
            mono[frame * 2 + 1] = (sample shr 8).toByte()
        }
        pcm.write(mono, 0, mono.size)
        frames += count
    }

    private fun limited(): ByteArray {
        val bytes = pcm.toByteArray()
        val most = maxMs * rate / 1000 * 2
        return if (bytes.size > most) bytes.copyOf(most.toInt()) else bytes
    }

    private companion object {
        const val WAIT_US = 5_000L
        const val INPUT_BYTES = 256 * 1024

        /** Encoders fill up the last block, that must not make a file too long. */
        const val TOLERANCE_MS = 200L
    }
}
