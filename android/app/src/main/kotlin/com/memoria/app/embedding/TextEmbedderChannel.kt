package com.memoria.app.embedding

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.text.textembedder.TextEmbedder
import com.google.mediapipe.tasks.text.textembedder.TextEmbedder.TextEmbedderOptions
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Bridges Flutter to Google MediaPipe Tasks `TextEmbedder`.
 *
 * There is no official Flutter plugin for MediaPipe Tasks Text, so this
 * platform channel is the entire native surface required to run semantic
 * embedding fully on-device. The `.tflite` model itself ships as a Flutter
 * asset (see assets/models/README.md) and is resolved to an Android asset
 * path via [FlutterInjector]'s asset lookup key.
 */
class TextEmbedderChannel(
    private val context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME: String = "com.memoria.app/text_embedder"
        private const val ERR_MODEL_NOT_FOUND = "MODEL_NOT_FOUND"
        private const val ERR_INIT_FAILED = "INIT_FAILED"
        private const val ERR_NOT_INITIALIZED = "NOT_INITIALIZED"
        private const val ERR_EMBED_FAILED = "EMBED_FAILED"
    }

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var textEmbedder: TextEmbedder? = null

    @Volatile
    private var embeddingDimension: Int = 0

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                val assetPath = call.argument<String>("modelAssetPath")
                if (assetPath.isNullOrBlank()) {
                    result.error("INVALID_ARGUMENT", "modelAssetPath is required", null)
                    return
                }
                initialize(assetPath, result)
            }
            "embed" -> {
                val text = call.argument<String>("text")
                if (text == null) {
                    result.error("INVALID_ARGUMENT", "text is required", null)
                    return
                }
                embed(text, result)
            }
            "isReady" -> result.success(textEmbedder != null)
            "dispose" -> {
                disposeEmbedder()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun initialize(assetPath: String, result: MethodChannel.Result) {
        executor.execute {
            try {
                val loader = FlutterInjector.instance().flutterLoader()
                val lookupKey = loader.getLookupKeyForAsset(assetPath)

                // Fail fast with a precise, catchable error rather than letting
                // MediaPipe throw deep inside native JNI when the asset is absent.
                val exists = try {
                    context.assets.open(lookupKey).use { true }
                } catch (_: Exception) {
                    false
                }
                if (!exists) {
                    postError(result, ERR_MODEL_NOT_FOUND,
                        "Text embedder model not found at assets/$assetPath. " +
                            "See assets/models/README.md for the required download step.")
                    return@execute
                }

                val baseOptions = BaseOptions.builder()
                    .setModelAssetPath(lookupKey)
                    .build()
                val options = TextEmbedderOptions.builder()
                    .setBaseOptions(baseOptions)
                    .setL2Normalize(true)
                    .setQuantize(false)
                    .build()

                val embedder = TextEmbedder.createFromOptions(context, options)

                // Probe once to learn the embedding dimensionality up front so
                // the Dart side can size its vector storage without a round trip.
                val probe = embedder.embed("memoria")
                val dimension = probe.embeddingResult().embeddings()[0].floatEmbedding().size

                textEmbedder = embedder
                embeddingDimension = dimension

                postSuccess(result, dimension)
            } catch (e: Exception) {
                postError(result, ERR_INIT_FAILED, "Failed to initialize MediaPipe TextEmbedder: ${e.message}")
            }
        }
    }

    private fun embed(text: String, result: MethodChannel.Result) {
        val embedder = textEmbedder
        if (embedder == null) {
            postError(result, ERR_NOT_INITIALIZED, "TextEmbedder.initialize() must succeed before embed()")
            return
        }
        executor.execute {
            try {
                val embedResult = embedder.embed(text)
                val floatEmbedding = embedResult.embeddingResult().embeddings()[0].floatEmbedding()
                val vector = ArrayList<Double>(floatEmbedding.size)
                for (v in floatEmbedding) {
                    vector.add(v.toDouble())
                }
                postSuccess(result, vector)
            } catch (e: Exception) {
                postError(result, ERR_EMBED_FAILED, "Failed to embed text: ${e.message}")
            }
        }
    }

    private fun disposeEmbedder() {
        textEmbedder?.close()
        textEmbedder = null
        embeddingDimension = 0
    }

    private fun postSuccess(result: MethodChannel.Result, value: Any?) {
        mainHandler.post { result.success(value) }
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String) {
        mainHandler.post { result.error(code, message, null) }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        disposeEmbedder()
        executor.shutdown()
    }
}
