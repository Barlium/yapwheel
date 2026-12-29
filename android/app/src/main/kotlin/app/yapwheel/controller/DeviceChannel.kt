package app.yapwheel.controller

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Microphone permission and how far the screen is turned. */
class DeviceChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "yapwheel/device")
    private var waiting: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "microphone" -> result.success(if (isGranted()) "granted" else "denied")
            "requestMicrophone" -> request(result)
            "openAppSettings" -> {
                activity.startActivity(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", activity.packageName, null),
                    ),
                )
                result.success(null)
            }
            "quarterTurns" -> result.success(quarterTurns())
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        answer("denied")
        channel.setMethodCallHandler(null)
    }

    /**
     * Android never says "blocked". It is blocked when it was refused and the
     * system would not want an explanation before the next question either.
     */
    fun onPermissionResult(requestCode: Int) {
        if (requestCode != REQUEST_MICROPHONE) return
        answer(
            when {
                isGranted() -> "granted"
                activity.shouldShowRequestPermissionRationale(MICROPHONE) -> "denied"
                else -> "blocked"
            },
        )
    }

    private fun request(result: MethodChannel.Result) {
        if (isGranted()) return result.success("granted")
        answer("denied")
        waiting = result
        activity.requestPermissions(arrayOf(MICROPHONE), REQUEST_MICROPHONE)
    }

    private fun answer(value: String) {
        waiting?.success(value)
        waiting = null
    }

    private fun isGranted() =
        activity.checkSelfPermission(MICROPHONE) == PackageManager.PERMISSION_GRANTED

    private fun quarterTurns(): Int {
        val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activity.display
        } else {
            @Suppress("DEPRECATION")
            activity.windowManager.defaultDisplay
        }
        return display?.rotation ?: 0
    }

    private companion object {
        const val MICROPHONE = Manifest.permission.RECORD_AUDIO
        const val REQUEST_MICROPHONE = 4710
    }
}
