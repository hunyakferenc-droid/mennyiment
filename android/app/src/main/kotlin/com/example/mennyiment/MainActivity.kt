package com.example.mennyiment

import android.os.Bundle
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var speech: TextToSpeech? = null
    private var speechReady = false
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mennyiment/life_speech")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text")
                        val language = call.argument<String>("language")
                        val volume = call.argument<Double>("volume")
                        if (text.isNullOrBlank() || text.length > 500 ||
                            language !in listOf("hu", "en") ||
                            volume == null || volume !in 0.0..1.0 || pending != null) {
                            result.success(false)
                        } else if (speechReady) {
                            result.success(speak(text, language!!, volume))
                        } else {
                            pending = result
                            speech?.shutdown()
                            speech = TextToSpeech(this) { status ->
                                runOnUiThread {
                                    speechReady = status == TextToSpeech.SUCCESS
                                    if (pending === result) {
                                        pending = null
                                        result.success(speechReady && speak(text, language!!, volume))
                                    }
                                }
                            }
                        }
                    }
                    "stop" -> {
                        stopSpeech()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun speak(text: String, language: String, volume: Double): Boolean {
        val engine = speech ?: return false
        val voice = engine.voices?.filter {
            it.locale.language == language && !it.isNetworkConnectionRequired &&
                !it.features.contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED)
        }?.sortedByDescending { it.quality }?.firstOrNull() ?: return false
        if (engine.setVoice(voice) != TextToSpeech.SUCCESS) return false
        val params = Bundle().apply { putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, volume.toFloat()) }
        return engine.speak(text, TextToSpeech.QUEUE_FLUSH, params, "menti-local") == TextToSpeech.SUCCESS
    }

    private fun stopSpeech() {
        pending?.success(false)
        pending = null
        speech?.stop()
    }

    override fun onPause() {
        stopSpeech()
        super.onPause()
    }

    override fun onDestroy() {
        stopSpeech()
        speech?.shutdown()
        speech = null
        super.onDestroy()
    }
}
