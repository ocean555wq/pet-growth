package com.petgrowth.pet_growth_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var embeddingChannel: MethodChannel? = null
    private var imageEmbedder: PetImageEmbedder? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val embedder = PetImageEmbedder(applicationContext.assets)
        imageEmbedder = embedder
        embeddingChannel = MethodChannel(
            messenger,
            "petgrowth/image_embedding",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method != "embed") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bytes = call.arguments as? ByteArray
                if (bytes == null || bytes.isEmpty() || bytes.size > 10 * 1024 * 1024) {
                    result.error("invalid_image", "Unsupported image data", null)
                    return@setMethodCallHandler
                }
                try {
                    result.success(embedder.embed(bytes))
                } catch (error: Exception) {
                    result.error("embedding_failed", error.message, null)
                } catch (error: LinkageError) {
                    result.error("model_unavailable", "Device inference runtime is unavailable", null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        embeddingChannel?.setMethodCallHandler(null)
        embeddingChannel = null
        imageEmbedder?.close()
        imageEmbedder = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
