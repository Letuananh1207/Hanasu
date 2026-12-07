package com.hanasu.hanasu

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Kênh `hanasu/anki`: đọc AnkiDroid qua ContentProvider công khai (FlashCardsContract). Chỉ đọc.
 * Phía Dart: lib/features/anki/data/android_anki_source.dart.
 */
class AnkiDroidChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "hanasu/anki"
        const val PERMISSION = "com.ichi2.anki.permission.READ_WRITE_DATABASE"
        const val PERMISSION_REQUEST = 4201
        private const val ANKIDROID = "com.ichi2.anki"
        private const val AUTHORITY = "com.ichi2.anki.flashcards"
        private val DECKS: Uri = Uri.parse("content://$AUTHORITY/decks")
        private val MODELS: Uri = Uri.parse("content://$AUTHORITY/models")
        private val NOTES: Uri = Uri.parse("content://$AUTHORITY/notes")
        private const val FIELD_SEPARATOR = "\u001f"
    }

    private val channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    private val io = Executors.newSingleThreadExecutor()
    private var pendingPermission: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "access" -> result.success(access())
            "requestPermission" -> requestPermission(result)
            "decks" -> background(result) { decks() }
            "noteTypes" -> background(result) { noteTypes() }
            "matureNotes" -> {
                val query = call.argument<String>("query")
                if (query == null) result.error("ARG", "thiếu query", null)
                else background(result) { notes(query, firstPerNoteType = false) }
            }
            "noteTypeSamples" -> {
                val query = call.argument<String>("query")
                if (query == null) result.error("ARG", "thiếu query", null)
                else background(result) { notes(query, firstPerNoteType = true) }
            }
            "openStore" -> {
                openStore()
                result.success(null)
            }
            "openAppSettings" -> {
                activity.startActivity(
                    Intent(
                        android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", activity.packageName, null),
                    )
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        io.shutdown()
    }

    /** Gọi từ MainActivity.onRequestPermissionsResult. */
    fun onPermissionResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != PERMISSION_REQUEST) return false
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingPermission?.success(granted)
        pendingPermission = null
        return true
    }

    private fun installed(): Boolean =
        activity.packageManager.resolveContentProvider(AUTHORITY, 0) != null

    private fun granted(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.M ||
            activity.checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED

    private fun access(): String = when {
        !installed() -> "notInstalled"
        !granted() -> "needsPermission"
        else -> "ready"
    }

    private fun requestPermission(result: MethodChannel.Result) {
        if (!installed()) return result.success(false)
        if (granted()) return result.success(true)
        if (pendingPermission != null) return result.error("BUSY", "đang xin quyền", null)
        pendingPermission = result
        activity.requestPermissions(arrayOf(PERMISSION), PERMISSION_REQUEST)
    }

    private fun background(result: MethodChannel.Result, work: () -> Any) {
        io.execute {
            try {
                val value = work()
                activity.runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                activity.runOnUiThread { result.error("ANKI", e.message, null) }
            }
        }
    }

    private fun decks(): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        activity.contentResolver.query(DECKS, arrayOf("deck_id", "deck_name"), null, null, null)?.use { c ->
            while (c.moveToNext()) out.add(mapOf("id" to c.getLong(0), "name" to c.getString(1)))
        } ?: throw IllegalStateException("không đọc được deck")
        return out
    }

    private fun noteTypes(): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        activity.contentResolver.query(MODELS, arrayOf("_id", "name", "field_names"), null, null, null)?.use { c ->
            while (c.moveToNext()) {
                out.add(
                    mapOf(
                        "id" to c.getLong(0),
                        "name" to c.getString(1),
                        "fields" to c.getString(2).split(FIELD_SEPARATOR),
                    )
                )
            }
        } ?: throw IllegalStateException("không đọc được note type")
        return out
    }

    private fun openStore() {
        try {
            activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$ANKIDROID")))
        } catch (e: ActivityNotFoundException) {
            activity.startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$ANKIDROID"))
            )
        }
    }

    /**
     * [query]: câu tìm kiếm Anki (AnkiDroid dùng `selection` của URI notes làm câu tìm kiếm).
     * [firstPerNoteType]: chỉ giữ note đầu tiên của mỗi note type (không chuyển cả deck qua kênh).
     */
    private fun notes(query: String, firstPerNoteType: Boolean): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        val seen = mutableSetOf<Long>()
        activity.contentResolver.query(NOTES, arrayOf("_id", "mid", "flds"), query, null, null)?.use { c ->
            while (c.moveToNext()) {
                if (firstPerNoteType && !seen.add(c.getLong(1))) continue
                out.add(
                    mapOf(
                        "id" to c.getLong(0),
                        "noteTypeId" to c.getLong(1),
                        "fields" to c.getString(2).split(FIELD_SEPARATOR),
                    )
                )
            }
        } ?: throw IllegalStateException("không đọc được note")
        return out
    }
}
