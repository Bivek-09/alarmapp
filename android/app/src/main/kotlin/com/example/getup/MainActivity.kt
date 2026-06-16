package com.example.getup

import android.app.AlarmManager
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.PowerManager
import android.os.Looper
import android.provider.Settings
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.getup/alarm_permissions"
    private val PICK_AUDIO_REQUEST = 1001
    private var wakeLock: PowerManager.WakeLock? = null
    private var pendingAudioPickResult: MethodChannel.Result? = null
    private var previewPlayer: MediaPlayer? = null
    private val previewHandler = Handler(Looper.getMainLooper())
    private val stopPreviewRunnable = Runnable { stopRingtonePreview() }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isExactAlarmGranted" -> {
                    result.success(isExactAlarmGranted())
                }
                "requestExactAlarm" -> {
                    requestExactAlarmPermission()
                    result.success(true)
                }
                "isBatteryOptimizationDisabled" -> {
                    result.success(isBatteryOptimizationDisabled())
                }
                "openBatteryOptimizationSettings" -> {
                    openBatteryOptimizationSettings()
                    result.success(true)
                }
                "acquireWakeLock" -> {
                    acquireWakeLock()
                    result.success(true)
                }
                "releaseWakeLock" -> {
                    releaseWakeLock()
                    result.success(true)
                }
                "pickAudioFile" -> {
                    pickAudioFile(result)
                }
                "previewRingtone" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("INVALID_PATH", "Ringtone path is required.", null)
                    } else {
                        previewRingtone(path, result)
                    }
                }
                "stopRingtonePreview" -> {
                    stopRingtonePreview()
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isExactAlarmGranted(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.canScheduleExactAlarms()
        } else {
            true // Pre-Android 12, exact alarm permission not needed
        }
    }

    private fun requestExactAlarmPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (!isExactAlarmGranted()) {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                    data = android.net.Uri.parse("package:$packageName")
                }
                startActivity(intent)
            }
        }
    }

    private fun isBatteryOptimizationDisabled(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            return powerManager.isIgnoringBatteryOptimizations(packageName)
        }
        return true // Pre-Android 6, battery optimization not applicable
    }

    private fun openBatteryOptimizationSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            if (!isBatteryOptimizationDisabled()) {
                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = android.net.Uri.parse("package:$packageName")
                }
                startActivity(intent)
            }
        }
    }

    private fun acquireWakeLock() {
        if (wakeLock == null) {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            wakeLock = powerManager.newWakeLock(
                PowerManager.FULL_WAKE_LOCK or
                PowerManager.ACQUIRE_CAUSES_WAKEUP or
                PowerManager.ON_AFTER_RELEASE,
                "GetUp:AlarmWakeLock"
            )
        }
        if (wakeLock?.isHeld == false) {
            wakeLock?.acquire(10 * 60 * 1000L) // 10 minutes max
        }
    }

    private fun releaseWakeLock() {
        if (wakeLock?.isHeld == true) {
            wakeLock?.release()
        }
    }

    private fun pickAudioFile(result: MethodChannel.Result) {
        if (pendingAudioPickResult != null) {
            result.error("PICK_IN_PROGRESS", "An audio picker is already open.", null)
            return
        }

        pendingAudioPickResult = result
        val contentIntent = Intent(Intent.ACTION_GET_CONTENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "audio/*"
        }
        val musicIntent = Intent(Intent.ACTION_PICK, MediaStore.Audio.Media.EXTERNAL_CONTENT_URI).apply {
            type = "audio/*"
        }
        val chooser = Intent.createChooser(contentIntent, "Select ringtone").apply {
            putExtra(Intent.EXTRA_INITIAL_INTENTS, arrayOf(musicIntent))
        }

        try {
            startActivityForResult(chooser, PICK_AUDIO_REQUEST)
        } catch (_: ActivityNotFoundException) {
            pendingAudioPickResult = null
            result.error("NO_AUDIO_PICKER", "No music picker found on this device.", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode != PICK_AUDIO_REQUEST) return

        val result = pendingAudioPickResult ?: return
        pendingAudioPickResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            result.success(null)
            return
        }

        try {
            val uri = data.data!!
            val displayName = getDisplayName(uri)
            val relativePath = copyAudioToAppStorage(uri, displayName)
            result.success(mapOf("path" to relativePath, "name" to displayName))
        } catch (e: Exception) {
            result.error("COPY_FAILED", e.localizedMessage, null)
        }
    }

    private fun getDisplayName(uri: Uri): String {
        contentResolver.query(uri, null, null, null, null)?.use { cursor ->
            val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (nameIndex >= 0 && cursor.moveToFirst()) {
                return cursor.getString(nameIndex)
            }
        }
        return "Custom ringtone"
    }

    private fun copyAudioToAppStorage(uri: Uri, displayName: String): String {
        val extension = getExtension(uri, displayName)
        val safeBaseName = displayName
            .substringBeforeLast('.', displayName)
            .replace(Regex("[^A-Za-z0-9_-]"), "_")
            .ifBlank { "ringtone" }
        val fileName = "${safeBaseName}_${System.currentTimeMillis()}.$extension"
        val appFlutterDir = File(filesDir.parentFile, "app_flutter")
        val ringtoneDir = File(appFlutterDir, "custom_ringtones")
        ringtoneDir.mkdirs()

        val destination = File(ringtoneDir, fileName)
        contentResolver.openInputStream(uri).use { input ->
            requireNotNull(input) { "Unable to open selected audio file." }
            destination.outputStream().use { output ->
                input.copyTo(output)
            }
        }

        return "custom_ringtones/$fileName"
    }

    private fun getExtension(uri: Uri, displayName: String): String {
        val fromName = displayName.substringAfterLast('.', "")
        if (fromName.isNotBlank()) return fromName.lowercase()

        val mimeType = contentResolver.getType(uri)
        return MimeTypeMap.getSingleton()
            .getExtensionFromMimeType(mimeType)
            ?.lowercase()
            ?: "mp3"
    }

    private fun previewRingtone(path: String, result: MethodChannel.Result) {
        try {
            stopRingtonePreview()

            previewPlayer = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )

                if (path.startsWith("assets/")) {
                    val descriptor = assets.openFd("flutter_assets/$path")
                    setDataSource(
                        descriptor.fileDescriptor,
                        descriptor.startOffset,
                        descriptor.length
                    )
                    descriptor.close()
                } else {
                    val file = if (path.startsWith("/")) {
                        File(path)
                    } else {
                        File(File(filesDir.parentFile, "app_flutter"), path)
                    }
                    setDataSource(file.absolutePath)
                }

                isLooping = false
                setOnCompletionListener { stopRingtonePreview() }
                prepare()
                start()
            }

            previewHandler.postDelayed(stopPreviewRunnable, 8000L)
            result.success(true)
        } catch (e: Exception) {
            stopRingtonePreview()
            result.error("PREVIEW_FAILED", e.localizedMessage, null)
        }
    }

    private fun stopRingtonePreview() {
        previewHandler.removeCallbacks(stopPreviewRunnable)
        previewPlayer?.run {
            try {
                if (isPlaying) stop()
            } catch (_: IllegalStateException) {
                // Player may already be released or not fully prepared.
            }
            release()
        }
        previewPlayer = null
    }

    override fun onDestroy() {
        super.onDestroy()
        stopRingtonePreview()
        releaseWakeLock()
    }
}
