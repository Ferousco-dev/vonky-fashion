package com.vonky.vonky_measure

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.RectF
import android.graphics.pdf.PdfDocument
import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        Updater(this).listen(flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vonky/paper")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    // Web links only, opened in the browser.
                    val link = (call.arguments as? String)?.let { android.net.Uri.parse(it) }
                    if (link?.scheme == "https" || link?.scheme == "http") {
                        startActivity(android.content.Intent(android.content.Intent.ACTION_VIEW, link))
                        result.success(null)
                    } else {
                        result.error("unavailable", null, null)
                    }
                    return@setMethodCallHandler
                }
                val png = call.arguments as? ByteArray
                val picture = png?.let { BitmapFactory.decodeByteArray(it, 0, it.size) }
                if (png == null || picture == null) {
                    result.error("unavailable", null, null)
                    return@setMethodCallHandler
                }
                try {
                    when (call.method) {
                        "share" -> share(png)
                        "print" -> print(picture)
                        else -> return@setMethodCallHandler result.notImplemented()
                    }
                    result.success(null)
                } catch (e: Exception) {
                    result.error("unavailable", null, null)
                }
            }
    }

    /** Opens Android's share sheet with the receipt as a picture. */
    private fun share(png: ByteArray) {
        // Kept in the app's own cache and lent out for reading only.
        val folder = File(cacheDir, "receipts").apply { mkdirs() }
        val file = File(folder, "receipt.png").apply { writeBytes(png) }
        val uri = FileProvider.getUriForFile(this, "$packageName.receipts", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            putExtra(Intent.EXTRA_STREAM, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(Intent.createChooser(send, null))
    }

    /** Opens Android's print screen with the receipt on one page. */
    private fun print(picture: Bitmap) {
        val manager = getSystemService(Context.PRINT_SERVICE) as PrintManager
        manager.print("Receipt", ReceiptPages(this, picture), null)
    }
}

/** One page with the receipt fitted inside it, drawn as a PDF. */
private class ReceiptPages(
    private val context: Context,
    private val picture: Bitmap,
) : PrintDocumentAdapter() {
    private var page: PrintAttributes? = null

    override fun onLayout(
        old: PrintAttributes?,
        new: PrintAttributes,
        signal: CancellationSignal?,
        callback: LayoutResultCallback,
        extras: Bundle?,
    ) {
        page = new
        val info = PrintDocumentInfo.Builder("receipt.pdf")
            .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
            .setPageCount(1)
            .build()
        callback.onLayoutFinished(info, old != new)
    }

    override fun onWrite(
        pages: Array<out PageRange>?,
        destination: ParcelFileDescriptor,
        signal: CancellationSignal?,
        callback: WriteResultCallback,
    ) {
        val size = page?.mediaSize ?: PrintAttributes.MediaSize.ISO_A4
        // Sizes come in thousandths of an inch; a PDF counts 72 to the inch.
        val width = size.widthMils * 72 / 1000
        val height = size.heightMils * 72 / 1000
        val pdf = PdfDocument()
        try {
            val sheet = pdf.startPage(PdfDocument.PageInfo.Builder(width, height, 1).create())
            val margin = 36f
            val scale = minOf(
                (width - margin * 2) / picture.width,
                (height - margin * 2) / picture.height,
            )
            val w = picture.width * scale
            val left = (width - w) / 2
            sheet.canvas.drawBitmap(
                picture, null, RectF(left, margin, left + w, margin + picture.height * scale), null,
            )
            pdf.finishPage(sheet)
            FileOutputStream(destination.fileDescriptor).use { pdf.writeTo(it) }
            callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
        } catch (e: Exception) {
            callback.onWriteFailed(null)
        } finally {
            pdf.close()
        }
    }
}
