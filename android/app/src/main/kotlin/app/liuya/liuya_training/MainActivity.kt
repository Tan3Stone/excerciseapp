package app.liuya.liuya_training

import android.media.AudioAttributes
import android.media.SoundPool
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var voice: GuideVoicePlayer? = null
    private var guideChannel: MethodChannel? = null
    private var settingsChannel: MethodChannel? = null
    private var foreground = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        voice = GuideVoicePlayer()
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        guideChannel = MethodChannel(messenger, "liuya/guide").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCoach" -> result.success(prefs.getString("coach", null) ?: prefs.getString("guide_coach", null))
                    "setCoach" -> {
                        val coach = call.arguments as? String
                        if (coach != null) {
                            prefs.edit().putString("coach", coach).putString("guide_coach", coach).apply()
                        }
                        result.success(null)
                    }
                    "prepare" -> {
                        val cues = call.arguments as? List<*>
                        cues?.filterIsInstance<String>()?.forEach { voice?.preload(it) }
                        result.success(null)
                    }
                    "play" -> {
                        val cue = call.arguments as? String
                        if (foreground && cue != null) voice?.play(cue)
                        result.success(null)
                    }
                    "stop" -> {
                        voice?.stop()
                        result.success(null)
                    }
                    "awake" -> {
                        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        if (foreground && call.arguments == true) {
                            window.addFlags(flag)
                        } else {
                            window.clearFlags(flag)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
        settingsChannel = MethodChannel(messenger, "liuya/settings").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> {
                        val stored = HashMap<String, Any?>()
                        for (key in listOf("language", "coach", "voiceEnabled", "keepScreenOn", "defaultGroups", "defaultRestSeconds", "defaultSpeed")) {
                            if (prefs.contains(key)) {
                                stored[key] = when (key) {
                                    "voiceEnabled", "keepScreenOn" -> prefs.getBoolean(key, false)
                                    "defaultGroups", "defaultRestSeconds" -> prefs.getInt(key, 0)
                                    "defaultSpeed" -> prefs.getFloat(key, 1f).toDouble()
                                    else -> prefs.getString(key, null)
                                }
                            }
                        }
                        if (!stored.containsKey("coach")) {
                            prefs.getString("guide_coach", null)?.let { stored["coach"] = it }
                        }
                        result.success(stored)
                    }
                    "set" -> {
                        @Suppress("UNCHECKED_CAST")
                        val values = call.arguments as? Map<*, *>
                        if (values != null) {
                            val editor = prefs.edit()
                            for ((rawKey, value) in values) {
                                val key = rawKey.toString()
                                when (value) {
                                    is String -> editor.putString(key, value)
                                    is Boolean -> editor.putBoolean(key, value)
                                    is Int -> editor.putInt(key, value)
                                    is Number -> editor.putFloat(key, value.toFloat())
                                }
                            }
                            if (values.containsKey("coach")) {
                                values["coach"]?.let { editor.putString("guide_coach", it.toString()) }
                            }
                            editor.apply()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private val prefs
        get() = getPreferences(MODE_PRIVATE)

    override fun onResume() {
        super.onResume()
        foreground = true
    }

    override fun onPause() {
        foreground = false
        voice?.stop()
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        super.onPause()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        guideChannel?.setMethodCallHandler(null)
        guideChannel = null
        settingsChannel?.setMethodCallHandler(null)
        settingsChannel = null
        voice?.release()
        voice = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private inner class GuideVoicePlayer {
        private val soundPool = SoundPool.Builder()
            .setMaxStreams(1)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
            )
            .build()
        private val samples = mutableMapOf<String, Int>()
        private val loaded = mutableSetOf<Int>()
        private var pending: Int? = null
        private var stream = 0

        init {
            soundPool.setOnLoadCompleteListener { _, sample, status ->
                if (status == 0) {
                    loaded.add(sample)
                    if (pending == sample && foreground) {
                        pending = null
                        start(sample)
                    }
                } else if (pending == sample) {
                    pending = null
                }
            }
        }

        fun preload(cue: String): Int = samples.getOrPut(cue) {
            val resourceName = "guide_" + cue.lowercase(Locale.ROOT)
            val resource = resources.getIdentifier(resourceName, "raw", packageName)
            if (resource == 0) 0 else soundPool.load(this@MainActivity, resource, 1)
        }

        fun play(cue: String) {
            stop()
            val sample = preload(cue)
            if (sample == 0) return
            if (sample in loaded) {
                start(sample)
            } else {
                pending = sample
            }
        }

        private fun start(sample: Int) {
            stream = soundPool.play(sample, 1f, 1f, 1, 0, 1f)
        }

        fun stop() {
            pending = null
            if (stream != 0) soundPool.stop(stream)
            stream = 0
        }

        fun release() {
            stop()
            soundPool.release()
        }
    }
}
