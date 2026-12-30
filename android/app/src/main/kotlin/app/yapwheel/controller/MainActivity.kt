package app.yapwheel.controller

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var network: NetworkChannel? = null
    private var device: DeviceChannel? = null
    private var decoder: DecoderChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        network = NetworkChannel(this, messenger)
        device = DeviceChannel(this, messenger)
        decoder = DecoderChannel(messenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        network?.dispose()
        device?.dispose()
        decoder?.dispose()
        network = null
        device = null
        decoder = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        device?.onPermissionResult(requestCode)
    }
}
