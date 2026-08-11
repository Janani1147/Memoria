package com.memoria.app

import com.memoria.app.embedding.TextEmbedderChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Single native entry point. Flutter owns the UI entirely; the only reason
 * this project needs a custom activity is to wire up the MediaPipe text
 * embedder platform channel, which has no official Flutter plugin.
 */
class MainActivity : FlutterActivity() {

    private var textEmbedderChannel: TextEmbedderChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        textEmbedderChannel = TextEmbedderChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        textEmbedderChannel?.dispose()
        textEmbedderChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
