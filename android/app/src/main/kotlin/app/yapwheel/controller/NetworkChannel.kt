package app.yapwheel.controller

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Keeps the app's traffic on the robot's Wi-Fi. That Wi-Fi has no internet, so
 * Android would otherwise send everything over mobile data.
 */
class NetworkChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "yapwheel/network")
    private val connectivity =
        activity.applicationContext.getSystemService(Context.CONNECTIVITY_SERVICE)
            as ConnectivityManager
    private val main = Handler(Looper.getMainLooper())
    private var binding: Binding? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "bind" -> bind(call.argument<Number>("timeoutMs")!!.toLong(), result)
            "release" -> {
                release()
                result.success(null)
            }
            "openWifiSettings" -> result.success(openWifiSettings())
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        release()
        channel.setMethodCallHandler(null)
    }

    private fun bind(timeoutMs: Long, result: MethodChannel.Result) {
        release()
        val next = Binding(result)
        binding = next
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .removeCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .build()
        try {
            connectivity.requestNetwork(request, next)
            next.isRegistered = true
        } catch (_: SecurityException) {
            // Some Android 6 builds refuse this although the permission is there.
            end(next, "failed")
            return
        }
        main.postDelayed({ if (next.isWaiting) end(next, "timeout") }, timeoutMs)
    }

    private fun release() {
        binding?.let { end(it, "failed") }
    }

    /** Answers a waiting call, unregisters and gives the normal network back. */
    private fun end(ended: Binding, answer: String) {
        ended.answer(answer)
        if (ended.isRegistered) {
            ended.isRegistered = false
            connectivity.unregisterNetworkCallback(ended)
        }
        if (binding === ended) {
            binding = null
            connectivity.bindProcessToNetwork(null)
        }
    }

    private fun openWifiSettings(): Boolean = try {
        activity.startActivity(Intent(Settings.ACTION_WIFI_SETTINGS))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** The system calls back on its own thread, so everything moves to main. */
    private inner class Binding(private var result: MethodChannel.Result?) :
        ConnectivityManager.NetworkCallback() {
        var isRegistered = false
        val isWaiting get() = result != null
        private var bound: Network? = null

        override fun onAvailable(network: Network) {
            main.post {
                if (binding !== this) return@post
                if (connectivity.bindProcessToNetwork(network)) {
                    bound = network
                    answer("bound")
                } else {
                    end(this, "failed")
                }
            }
        }

        override fun onLost(network: Network) {
            main.post {
                if (binding !== this || network != bound) return@post
                end(this, "failed")
                channel.invokeMethod("lost", null)
            }
        }

        fun answer(value: String) {
            result?.success(value)
            result = null
        }
    }
}
