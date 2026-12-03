package com.moror.browser.data

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import androidx.core.content.ContextCompat
import com.moror.browser.R
import java.io.File
import java.io.FileOutputStream

object SplashManager {

    private const val CUSTOM_SPLASH_FILE_NAME = "custom_splash.png"

    fun getCustomSplashFile(context: Context): File {
        return File(context.applicationContext.filesDir, CUSTOM_SPLASH_FILE_NAME)
    }

    fun hasCustomSplash(context: Context): Boolean {
        val file = getCustomSplashFile(context)
        return file.exists() && file.length() > 0
    }

    fun saveCustomSplash(context: Context, uri: Uri): Boolean {
        return try {
            val targetFile = getCustomSplashFile(context)
            val tempFile = File(context.applicationContext.filesDir, "custom_splash_tmp.png")

            context.applicationContext.contentResolver.openInputStream(uri)?.use { input ->
                val originalBitmap = BitmapFactory.decodeStream(input)
                if (originalBitmap != null) {
                    FileOutputStream(tempFile).use { fos ->
                        originalBitmap.compress(Bitmap.CompressFormat.PNG, 100, fos)
                        fos.fd.sync()
                    }
                } else {
                    return false
                }
            }

            if (tempFile.exists() && tempFile.length() > 0) {
                if (targetFile.exists()) {
                    targetFile.delete()
                }
                tempFile.renameTo(targetFile)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    fun resetToDefault(context: Context): Boolean {
        return try {
            val file = getCustomSplashFile(context)
            if (file.exists()) {
                file.delete()
            } else {
                true
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    fun loadSplashDrawable(context: Context): Drawable {
        val file = getCustomSplashFile(context)
        if (file.exists() && file.length() > 0) {
            try {
                val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                if (bitmap != null) {
                    return BitmapDrawable(context.resources, bitmap)
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
        return ContextCompat.getDrawable(context, R.drawable.splash_screen_bg)
            ?: ContextCompat.getDrawable(context, android.R.color.black)!!
    }
}
