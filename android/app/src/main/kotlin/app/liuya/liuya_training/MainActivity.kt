package app.liuya.liuya_training

import android.content.Intent
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var voice: GuideVoicePlayer? = null
    private var guideChannel: MethodChannel? = null
    private var started = false
    private var keepScreenOnRequested = false
    private var keepAliveActive = false
    private var keepAliveCpu = false
    private var keepAliveTitle: String? = null
    private var keepAlivePendingStart = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        voice = GuideVoicePlayer()
        guideChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "liuya/guide").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCoach" -> result.success(getPreferences(MODE_PRIVATE).getString("guide_coach", null))
                    "setCoach" -> {
                        val coach = call.arguments as? String
                        if (coach != null) {
                            getPreferences(MODE_PRIVATE).edit().putString("guide_coach", coach).apply()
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
                        if (cue != null) voice?.play(cue)
                        result.success(null)
                    }
                    "stop" -> {
                        voice?.stop()
                        result.success(null)
                    }
                    "awake" -> {
                        keepScreenOnRequested = call.arguments == true
                        applyKeepScreenOn()
                        result.success(null)
                    }
                    "keepAlive" -> {
                        val args = call.arguments as? Map<*, *>
                        val active = args?.get("active") == true
                        val keepCpuAwake = args?.get("keepCpuAwake") == true
                        val title = args?.get("title") as? String
                        updateKeepAlive(active, keepCpuAwake, title)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun applyKeepScreenOn() {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (started && keepScreenOnRequested) {
            window.addFlags(flag)
        } else {
            window.clearFlags(flag)
        }
    }

    private fun updateKeepAlive(active: Boolean, keepCpuAwake: Boolean, title: String?) {
        keepAliveActive = active
        keepAliveCpu = keepCpuAwake
        keepAliveTitle = title
        val intent = Intent(this, WorkoutKeepAliveService::class.java)
        if (active) {
            intent.action = WorkoutKeepAliveService.ACTION_START
            intent.putExtra(WorkoutKeepAliveService.EXTRA_KEEP_CPU_AWAKE, keepCpuAwake)
            intent.putExtra(WorkoutKeepAliveService.EXTRA_TITLE, title)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    startForegroundService(intent)
                } else {
                    startService(intent)
                }
                keepAlivePendingStart = false
            } catch (_: IllegalStateException) {
                keepAlivePendingStart = true
            } catch (_: SecurityException) {
                keepAlivePendingStart = true
            }
        } else {
            keepAlivePendingStart = false
            stopService(intent)
        }
    }

    override fun onStart() {
        super.onStart()
        started = true
        applyKeepScreenOn()
    }

    override fun onResume() {
        super.onResume()
        if (keepAlivePendingStart && keepAliveActive) {
            updateKeepAlive(true, keepAliveCpu, keepAliveTitle)
        }
    }

    override fun onStop() {
        started = false
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        keepScreenOnRequested = false
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        updateKeepAlive(false, false, null)
        guideChannel?.setMethodCallHandler(null)
        guideChannel = null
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
                    if (pending == sample) {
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
