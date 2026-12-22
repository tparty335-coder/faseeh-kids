package com.faseeh.kids

import android.Manifest
import android.content.pm.PackageManager
import android.media.MediaRecorder
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackState
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val assetPackChannelName = "com.faseeh.kids/asset_packs"
    private val recorderChannelName = "com.faseeh.kids/pronunciation_recorder"
    private val audioPermissionRequestCode = 4401

    private val recorderLock = Any()
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var mediaRecorder: MediaRecorder? = null
    private var recordingFile: File? = null
    private var recordingStartMs: Long = 0L
    private var maxDurationReached: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, assetPackChannelName)
            .setMethodCallHandler { call, result ->
                val packName = call.argument<String>("packName") ?: "units_6_to_28"
                val manager = AssetPackManagerFactory.getInstance(applicationContext)

                when (call.method) {
                    "getAssetPackPath" -> {
                        val location = manager.getPackLocation(packName)
                        result.success(location?.assetsPath())
                    }
                    "ensureAssetPack" -> {
                        val existing = manager.getPackLocation(packName)
                        if (existing != null) {
                            result.success("available")
                            return@setMethodCallHandler
                        }
                        manager.getPackStates(listOf(packName))
                            .addOnSuccessListener { states ->
                                val state: AssetPackState? = states.packStates()[packName]
                                when (state?.status()) {
                                    AssetPackStatus.COMPLETED -> result.success("available")
                                    AssetPackStatus.PENDING,
                                    AssetPackStatus.DOWNLOADING,
                                    AssetPackStatus.TRANSFERRING -> result.success("downloading")
                                    AssetPackStatus.NOT_INSTALLED,
                                    AssetPackStatus.FAILED,
                                    AssetPackStatus.CANCELED -> {
                                        manager.fetch(listOf(packName))
                                        result.success("downloading")
                                    }
                                    // Inline/sideloaded APK builds have no Play pack metadata.
                                    else -> result.success("available")
                                }
                            }
                            .addOnFailureListener {
                                // Safe fallback when sideloaded without Google Play session.
                                result.success("available")
                            }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, recorderChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasPermission" -> {
                        result.success(hasAudioPermission())
                    }
                    "requestPermission" -> {
                        if (hasAudioPermission()) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        pendingPermissionResult?.success(false)
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.RECORD_AUDIO),
                            audioPermissionRequestCode
                        )
                    }
                    "startRecording" -> {
                        if (!hasAudioPermission()) {
                            result.error("permission_denied", "RECORD_AUDIO not granted", null)
                            return@setMethodCallHandler
                        }
                        try {
                            synchronized(recorderLock) {
                                releaseAndDeleteRecordingLocked()
                                val outFile = File.createTempFile("pronounce_", ".m4a", cacheDir)
                                val recorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                    MediaRecorder(this)
                                } else {
                                    @Suppress("DEPRECATION")
                                    MediaRecorder()
                                }
                                maxDurationReached = false
                                recorder.setAudioSource(MediaRecorder.AudioSource.MIC)
                                recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                                recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                                recorder.setAudioSamplingRate(16000)
                                recorder.setAudioChannels(1)
                                recorder.setAudioEncodingBitRate(32000)
                                recorder.setMaxDuration(5000)
                                recorder.setOnInfoListener { _, what, _ ->
                                    if (what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED) {
                                        synchronized(recorderLock) {
                                            maxDurationReached = true
                                        }
                                    }
                                }
                                recorder.setOutputFile(outFile.absolutePath)
                                recorder.prepare()
                                recorder.start()

                                mediaRecorder = recorder
                                recordingFile = outFile
                                recordingStartMs = System.currentTimeMillis()
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            synchronized(recorderLock) {
                                releaseAndDeleteRecordingLocked()
                            }
                            result.error("record_start_failed", e.message, null)
                        }
                    }
                    "getAmplitude" -> {
                        val amp = synchronized(recorderLock) {
                            if (maxDurationReached) {
                                0.0
                            } else {
                                try {
                                    (mediaRecorder?.maxAmplitude ?: 0).toDouble() / 32767.0
                                } catch (_: Exception) {
                                    0.0
                                }
                            }
                        }
                        result.success(amp.coerceIn(0.0, 1.0))
                    }
                    "stopRecording" -> {
                        val recorder: MediaRecorder?
                        val file: File?
                        val elapsed: Long
                        synchronized(recorderLock) {
                            recorder = mediaRecorder
                            file = recordingFile
                            elapsed = (System.currentTimeMillis() - recordingStartMs).coerceAtLeast(0L)
                            mediaRecorder = null
                            recordingFile = null
                            maxDurationReached = false
                        }
                        try {
                            recorder?.apply {
                                try {
                                    stop()
                                } catch (_: Exception) {
                                    // Clip may have auto-stopped at maxDuration or been too short.
                                }
                                reset()
                                release()
                            }
                            val bytes = if (file != null && file.exists()) file.readBytes() else ByteArray(0)
                            result.success(
                                mapOf(
                                    "bytes" to bytes,
                                    "mimeType" to "audio/mp4",
                                    "durationMs" to elapsed.toInt()
                                )
                            )
                        } catch (e: Exception) {
                            result.error("record_stop_failed", e.message, null)
                        } finally {
                            // Never leave child voice clips on disk.
                            try {
                                file?.delete()
                            } catch (_: Exception) {
                            }
                        }
                    }
                    "cancelAndCleanup" -> {
                        synchronized(recorderLock) {
                            releaseAndDeleteRecordingLocked()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == audioPermissionRequestCode) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }

    override fun onPause() {
        synchronized(recorderLock) {
            releaseAndDeleteRecordingLocked()
        }
        super.onPause()
    }

    override fun onDestroy() {
        pendingPermissionResult?.success(false)
        pendingPermissionResult = null
        synchronized(recorderLock) {
            releaseAndDeleteRecordingLocked()
        }
        super.onDestroy()
    }

    private fun hasAudioPermission(): Boolean =
        ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED

    private fun releaseAndDeleteRecordingLocked() {
        val recorder = mediaRecorder
        val file = recordingFile
        mediaRecorder = null
        recordingFile = null
        maxDurationReached = false
        try {
            recorder?.apply {
                try {
                    stop()
                } catch (_: Exception) {
                }
                reset()
                release()
            }
        } catch (_: Exception) {
        }
        try {
            file?.delete()
        } catch (_: Exception) {
        }
    }
}
