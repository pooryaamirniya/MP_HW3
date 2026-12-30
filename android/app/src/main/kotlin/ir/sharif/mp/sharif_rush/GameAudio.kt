package ir.sharif.mp.sharif_rush

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import android.util.Log

/** All playback requests, callbacks and lifecycle events run on the main thread. */
internal class GameAudio(context: Context) {
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()
    private val samples = mapOf(
        "coin" to R.raw.coin, "hit" to R.raw.hit, "jump" to R.raw.jump,
        "slide" to R.raw.slide, "lane" to R.raw.lane, "power" to R.raw.power,
        "over" to R.raw.over,
    )
    private val ready = mutableSetOf<Int>()
    private val streams = IntArray(6)
    private var nextStream = 0
    private var playing = false
    var foreground = false
        set(value) {
            field = value
            if (!value) pause()
        }

    private val pool = safely {
        SoundPool.Builder()
            .setMaxStreams(streams.size)
            .setAudioAttributes(
                AudioAttributes.Builder(attributes)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .build()
    }
    private val ids: Map<String, Int?>
    private val music = safely {
        MediaPlayer.create(context, R.raw.campus, attributes, 0)
    }

    init {
        pool?.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) ready.add(id)
        }
        ids = samples.mapValues { (_, raw) -> safely { pool?.load(context, raw, 1) } }
        safely {
            music?.apply {
                isLooping = true
                setVolume(0.25f, 0.25f)
                setOnErrorListener { _, what, extra ->
                    Log.w("GameAudio", "Soundtrack error $what ($extra)")
                    true
                }
            }
        }
    }

    fun handle(method: String): Boolean {
        when (method) {
            "play" -> if (foreground && !playing) {
                playing = true
                safely { music?.start() }
            }
            "pause" -> pause()
            "reset" -> {
                pause()
                safely { music?.seekTo(0) }
            }
            in samples -> if (foreground && (playing || method == "over")) {
                ids[method]?.takeIf { it in ready }?.let { id ->
                    safely {
                        // Stop the oldest slot before reuse. This keeps even
                        // overlapping short effects addressable during pause.
                        stopStream(nextStream)
                        streams[nextStream] = pool?.play(id, 0.65f, 0.65f, 1, 0, 1f) ?: 0
                        nextStream = (nextStream + 1) % streams.size
                    }
                }
            }
            else -> return false
        }
        return true
    }

    private fun stopStream(index: Int) {
        if (streams[index] != 0) {
            pool?.stop(streams[index])
            streams[index] = 0
        }
    }

    private fun pause() {
        if (playing) safely { music?.pause() }
        playing = false
        for (index in streams.indices) safely { stopStream(index) }
    }

    fun release() {
        safely { music?.release() }
        safely { pool?.release() }
    }

    // Audio hardware and codecs are optional. A failure must not end a run.
    private inline fun <T> safely(action: () -> T): T? = try {
        action()
    } catch (error: RuntimeException) {
        Log.w("GameAudio", "Playback unavailable", error)
        null
    }
}
