package com.studycompanion.study_companion

import com.studycompanion.study_companion.blocker.BlockerPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var blockerPlugin: BlockerPlugin? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        blockerPlugin = BlockerPlugin(this, flutterEngine.dartExecutor.binaryMessenger).also {
            it.register()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        blockerPlugin?.onRequestPermissionsResult(requestCode, grantResults)
    }

    override fun onDestroy() {
        blockerPlugin?.dispose()
        blockerPlugin = null
        super.onDestroy()
    }
}
