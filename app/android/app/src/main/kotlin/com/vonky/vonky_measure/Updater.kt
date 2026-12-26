package com.vonky.vonky_measure

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/**
 * Hands a downloaded Vonky to Android's installer. Only a file in the app's
 * own update folder, whose fingerprint is the one the server published and
 * which is Vonky inside, ever gets there. The person still taps Install.
 */
class Updater(private val activity: Activity) {
    private val folder get() = File(activity.cacheDir, "updates")

    fun listen(messenger: BinaryMessenger) {
        MethodChannel(messenger, "vonky/update").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    // The kind of chip, so the app asks for the package that fits.
                    "abi" -> result.success(Build.SUPPORTED_ABIS.firstOrNull())
                    "folder" -> result.success(emptied().path)
                    "clear" -> result.success(folder.deleteRecursively())
                    "install" -> install(call, result)
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("unavailable", null, null)
            }
        }
    }

    /** The update folder, with nothing left in it from an earlier try. */
    private fun emptied(): File {
        folder.deleteRecursively()
        folder.mkdirs()
        return folder
    }

    private fun install(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val sha256 = call.argument<String>("sha256")
        val file = path?.let { File(it).canonicalFile }
        // Nothing outside the update folder, whatever path was sent.
        if (file == null || sha256 == null || file.parentFile != folder.canonicalFile || !file.isFile) {
            return result.error("unavailable", null, null)
        }
        // Reading a whole package takes a moment, so not on the screen's thread.
        Thread {
            val problem = try {
                check(file, sha256)
            } catch (e: Exception) {
                "unavailable"
            }
            if (problem != null) file.delete()
            activity.runOnUiThread {
                try {
                    when {
                        problem != null -> result.error(problem, null, null)
                        !allowed() -> result.success("allow")
                        else -> {
                            open(file)
                            result.success("opened")
                        }
                    }
                } catch (e: Exception) {
                    result.error("unavailable", null, null)
                }
            }
        }.start()
    }

    /** Null when [file] is the published package and is Vonky inside. */
    private fun check(file: File, sha256: String): String? {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val part = ByteArray(1 shl 16)
            while (true) {
                val read = input.read(part)
                if (read < 0) break
                digest.update(part, 0, read)
            }
        }
        val sum = digest.digest().joinToString("") { "%02x".format(it) }
        if (!MessageDigest.isEqual(sum.toByteArray(), sha256.toByteArray())) return "fingerprint"
        val inside = activity.packageManager.getPackageArchiveInfo(file.path, 0)
        return if (inside?.packageName == activity.packageName) null else "not_vonky"
    }

    /** False when the person has not yet let Vonky install apps. Opens that setting. */
    private fun allowed(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true
        if (activity.packageManager.canRequestPackageInstalls()) return true
        activity.startActivity(
            Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${activity.packageName}")),
        )
        return false
    }

    /** Opens Android's installer on [file], lent for reading only. */
    private fun open(file: File) {
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.receipts", file)
        activity.startActivity(
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            },
        )
    }
}
