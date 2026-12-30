package com.hapticone.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Bundle
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    companion object {
        private const val VOICE_CHANNEL = "com.hapticone.app/voice_expense"
        private const val ACTION_VOICE_EXPENSE = "com.hapticone.app.ACTION_VOICE_EXPENSE"
        private const val REQUEST_SPEECH_RECOGNITION = 9104
    }

    private var voiceChannel: MethodChannel? = null
    private var pendingVoiceLaunch: Map<String, Any>? = null
    private var pendingSpeechResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOICE_CHANNEL)
        voiceChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startVoiceRecognition" -> {
                    val locale = call.argument<String>("locale") ?: "en-IN"
                    launchSpeechRecognizer(locale, result)
                }

                "stopVoiceRecognition" -> {
                    pendingSpeechResult?.error("CANCELLED", "Voice listening cancelled.", null)
                    pendingSpeechResult = null
                    result.success(null)
                }

                "getPendingVoiceLaunch" -> {
                    val payload = pendingVoiceLaunch
                    pendingVoiceLaunch = null
                    result.success(payload)
                }

                else -> result.notImplemented()
            }
        }

        val initial = pendingVoiceLaunch
        if (initial != null) {
            pendingVoiceLaunch = null
            channel.invokeMethod("onVoiceExpenseLaunched", initial)
        }
    }

    private fun handleIncomingIntent(intent: Intent?) {
        if (intent == null) return

        val data = intent.data
        val isVoiceScheme =
            (data?.scheme?.lowercase(Locale.ROOT) == "voryn" ||
                data?.scheme?.lowercase(Locale.ROOT) == "haptic") &&
                (data?.host?.lowercase(Locale.ROOT) == "voice-expense" ||
                    data?.host?.lowercase(Locale.ROOT) == "voice_expense")

        val isVoiceAction = intent.action == ACTION_VOICE_EXPENSE

        if (!isVoiceAction && !isVoiceScheme) return

        val queryParam =
            data?.getQueryParameter("q")
                ?: data?.getQueryParameter("query")
                ?: data?.getQueryParameter("utterance")
                ?: intent.getStringExtra("query")
                ?: intent.getStringExtra("utterance")
                ?: intent.getStringExtra("thing.name")

        val trimmedQuery = queryParam?.trim().orEmpty()
        val payload = hashMapOf<String, Any>(
            "autoListen" to trimmedQuery.isEmpty()
        )
        if (trimmedQuery.isNotEmpty()) {
            payload["query"] = trimmedQuery
        }

        val channel = voiceChannel
        if (channel != null) {
            channel.invokeMethod("onVoiceExpenseLaunched", payload)
        } else {
            pendingVoiceLaunch = payload
        }
    }

    private fun launchSpeechRecognizer(localeTag: String, result: MethodChannel.Result) {
        pendingSpeechResult?.error("CANCELLED", "Replaced by a new speech request.", null)
        pendingSpeechResult = result

        val speechIntent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, localeTag)
            putExtra(
                RecognizerIntent.EXTRA_PROMPT,
                "Speak your expense (e.g. 250 rupees petrol expense)"
            )
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        }

        try {
            @Suppress("DEPRECATION")
            startActivityForResult(speechIntent, REQUEST_SPEECH_RECOGNITION)
        } catch (_: ActivityNotFoundException) {
            pendingSpeechResult = null
            result.error(
                "SPEECH_UNAVAILABLE",
                "Speech recognition service is not installed on this device. Please type your expense below.",
                null
            )
        } catch (e: Exception) {
            pendingSpeechResult = null
            result.error(
                "SPEECH_ERROR",
                e.localizedMessage ?: "Unable to start speech recognition.",
                null
            )
        }
    }

    @Deprecated("Required for FlutterActivity speech recognition result handling")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_SPEECH_RECOGNITION) {
            val callback = pendingSpeechResult
            pendingSpeechResult = null
            if (callback == null) return

            if (resultCode == Activity.RESULT_OK && data != null) {
                val matches = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                val transcript = matches?.firstOrNull()?.trim()
                if (!transcript.isNullOrEmpty()) {
                    callback.success(transcript)
                } else {
                    callback.success(null)
                }
            } else {
                callback.error("CANCELLED", "Voice listening cancelled.", null)
            }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}
