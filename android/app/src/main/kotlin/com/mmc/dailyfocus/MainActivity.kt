package com.mmc.dailyfocus

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/** Yedek dosyasını Android'in dosya seçicisiyle kaydeder ve açar. */
class MainActivity : FlutterActivity() {
    private class Pending(val file: File, val result: MethodChannel.Result)

    private var pending: Pending? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dailyfocus/backup_files")
            .setMethodCallHandler { call, result ->
                val file = File(call.argument<String>("path")!!)
                when (call.method) {
                    "save" -> ask(
                        SAVE,
                        Intent(Intent.ACTION_CREATE_DOCUMENT)
                            .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                        Pending(file, result),
                    )
                    "pick" -> ask(
                        PICK,
                        Intent(Intent.ACTION_OPEN_DOCUMENT),
                        Pending(file, result),
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private fun ask(code: Int, intent: Intent, request: Pending) {
        if (pending != null) return request.result.error("busy", null, null)
        pending = request
        intent.addCategory(Intent.CATEGORY_OPENABLE)
            .setType(if (code == SAVE) "application/octet-stream" else "*/*")
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, code)
        } catch (e: ActivityNotFoundException) {
            pending = null
            request.result.error("io", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE && requestCode != PICK) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val request = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            return request.result.success(null)
        }
        thread {
            val answer = runCatching {
                if (requestCode == SAVE) write(request.file, uri) else read(uri, request.file)
            }
            runOnUiThread {
                answer.fold(
                    { request.result.success(it) },
                    { request.result.error("io", it.message, null) },
                )
            }
        }
    }

    private fun write(source: File, uri: Uri): String {
        try {
            val output = contentResolver.openOutputStream(uri, "wt") ?: throw IOException("output")
            output.use { to -> source.inputStream().use { it.copyTo(to) } }
        } catch (e: Exception) {
            // Yarım dosya yedek sanılmasın.
            runCatching { DocumentsContract.deleteDocument(contentResolver, uri) }
            throw e
        }
        return nameOf(uri)
    }

    private fun read(uri: Uri, target: File): String {
        val input = contentResolver.openInputStream(uri) ?: throw IOException("input")
        input.use { from ->
            target.outputStream().use { to ->
                val buffer = ByteArray(64 * 1024)
                var total = 0L
                while (true) {
                    val count = from.read(buffer)
                    if (count < 0) break
                    total += count
                    if (total > MAX_BYTES) throw IOException("too large")
                    to.write(buffer, 0, count)
                }
            }
        }
        return nameOf(uri)
    }

    private fun nameOf(uri: Uri): String = runCatching {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
    }.getOrNull() ?: ""

    private companion object {
        const val SAVE = 7301
        const val PICK = 7302

        /** Yanlışlıkla seçilen büyük dosya telefonu doldurmasın. */
        const val MAX_BYTES = 200L * 1024 * 1024
    }
}
