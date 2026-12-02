package com.petgrowth.pet_growth_app

import android.content.res.AssetManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.os.Build
import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.max
import kotlin.math.roundToInt
import kotlin.math.sqrt

internal class PetImageEmbedder(private val assets: AssetManager) : AutoCloseable {
    private var interpreter: Interpreter? = null

    @Synchronized
    fun embed(image: ByteArray): FloatArray {
        val network = interpreter ?: load().also { interpreter = it }
        val decoded = decode(image)
        var square: Bitmap? = null
        var resized: Bitmap? = null
        val input = ByteBuffer.allocateDirect(SIZE * SIZE * 3 * Float.SIZE_BYTES)
            .order(ByteOrder.nativeOrder())
        try {
            val edge = minOf(decoded.width, decoded.height)
            require(edge >= 32) { "Image is too small" }
            square = Bitmap.createBitmap(decoded, (decoded.width - edge) / 2, (decoded.height - edge) / 2, edge, edge)
            resized = Bitmap.createScaledBitmap(square, SIZE, SIZE, true)
            val pixels = IntArray(SIZE * SIZE)
            resized.getPixels(pixels, 0, SIZE, 0, 0, SIZE, SIZE)
            for (pixel in pixels) {
                input.putFloat(((pixel shr 16) and 255) / 255f)
                input.putFloat(((pixel shr 8) and 255) / 255f)
                input.putFloat((pixel and 255) / 255f)
            }
        } finally {
            if (resized != null && resized !== square && resized !== decoded) resized.recycle()
            if (square != null && square !== decoded) square.recycle()
            decoded.recycle()
        }
        input.rewind()
        val output = arrayOf(FloatArray(DIMENSIONS))
        network.run(input, output)
        val vector = output[0]
        val norm = sqrt(vector.sumOf { it.toDouble() * it })
        require(norm.isFinite() && norm > 0) { "Invalid embedding" }
        return FloatArray(DIMENSIONS) { (vector[it] / norm).toFloat() }
    }

    private fun load(): Interpreter {
        val bytes = assets.open("mobilenet_v3_small.tflite").use { it.readBytes() }
        val model = ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder())
        model.put(bytes)
        model.rewind()
        val loaded = Interpreter(model, Interpreter.Options().setNumThreads(2))
        if (!loaded.getInputTensor(0).shape().contentEquals(intArrayOf(1, SIZE, SIZE, 3)) ||
            !loaded.getOutputTensor(0).shape().contentEquals(intArrayOf(1, DIMENSIONS))) {
            loaded.close()
            error("Incompatible pet embedding model")
        }
        return loaded
    }

    private fun decode(image: ByteArray): Bitmap {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(ByteBuffer.wrap(image))) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                val width = info.size.width
                val height = info.size.height
                val scale = minOf(1.0, 768.0 / max(width, height))
                decoder.setTargetSize(max(1, (width * scale).roundToInt()), max(1, (height * scale).roundToInt()))
            }
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(image, 0, image.size, bounds)
        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / sample > 768) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        return BitmapFactory.decodeByteArray(image, 0, image.size, options) ?: error("Cannot decode image")
    }

    @Synchronized
    override fun close() {
        interpreter?.close()
        interpreter = null
    }

    private companion object {
        const val SIZE = 224
        const val DIMENSIONS = 1024
    }
}
