package ir.sharif.mp.sharif_rush

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var audio: GameAudio? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Extend the sky into the cutout. Flutter SafeArea protects controls.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val gameAudio = GameAudio(applicationContext)
        audio = gameAudio
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sharif_rush/audio")
        channel?.setMethodCallHandler { call, result ->
            if (gameAudio.handle(call.method)) result.success(null) else result.notImplemented()
        }
    }

    override fun onResume() {
        super.onResume()
        // Only a new "play" from the game can restart a paused soundtrack.
        audio?.foreground = true
    }

    override fun onPause() {
        audio?.foreground = false
        super.onPause()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        audio?.release()
        audio = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
