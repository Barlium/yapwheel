package app.yapwheel.controller

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

/** Decodes audio files beside the main thread and tells how far it is. */
class DecoderChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "yapwheel/decoder")
    private val main = Handler(Looper.getMainLooper())
    private val jobs = HashMap<Int, AudioFileDecoder>()

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "decode" -> decode(
                call.argument<Int>("id")!!,
                call.argument<String>("path")!!,
                call.argument<Number>("maxMs")!!.toLong(),
                result,
            )
            "cancel" -> {
                jobs[call.argument<Int>("id")!!]?.isCancelled = true
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        jobs.values.forEach { it.isCancelled = true }
        jobs.clear()
        channel.setMethodCallHandler(null)
    }

    private fun decode(id: Int, path: String, maxMs: Long, result: MethodChannel.Result) {
        var shown = 0
        val job = AudioFileDecoder(path, maxMs) { share ->
            val percent = (share * 100).toInt()
            if (percent > shown) {
                shown = percent
                main.post {
                    if (id in jobs) {
                        channel.invokeMethod("progress", mapOf("id" to id, "share" to share))
                    }
                }
            }
        }
        jobs[id] = job
        thread(name = "decoder") {
            val answer = runCatching { job.decode() }
            main.post { if (jobs.remove(id) != null) reply(answer, result) }
        }
    }

    /** No samples mean that it was cancelled. */
    private fun reply(answer: Result<DecodedAudio?>, result: MethodChannel.Result) =
        answer.fold(
            { audio -> result.success(audio?.let { mapOf("rate" to it.rate, "pcm" to it.pcm) }) },
            { error ->
                val code = (error as? DecodeException)?.code ?: "broken"
                result.error(code, error.toString(), null)
            },
        )
}
