package com.example.appdna

import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.zip.ZipFile

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.appdna/apps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getInstalledApps") {
                val includeSystem = call.argument<Boolean>("includeSystem") ?: false
                Thread {
                    try {
                        val apps = getInstalledApps(includeSystem)
                        runOnUiThread {
                            result.success(apps)
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            result.error("ERROR", e.message, null)
                        }
                    }
                }.start()
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getInstalledApps(includeSystem: Boolean): List<Map<String, Any?>> {
        val pm = packageManager
        val packages = pm.getInstalledPackages(PackageManager.GET_PERMISSIONS or PackageManager.GET_META_DATA)
        val appList = mutableListOf<Map<String, Any?>>()

        for (packageInfo in packages) {
            val appInfo = packageInfo.applicationInfo ?: continue
            val isSystemApp = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0

            if (!includeSystem && isSystemApp) {
                continue
            }

            try {
                val apkFile = File(appInfo.sourceDir)
                if (!apkFile.exists()) continue

                val map = mutableMapOf<String, Any?>()
                map["packageName"] = packageInfo.packageName
                map["appName"] = pm.getApplicationLabel(appInfo).toString()
                map["versionName"] = packageInfo.versionName ?: "Unknown"
                map["versionCode"] = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    packageInfo.longVersionCode
                } else {
                    @Suppress("DEPRECATION")
                    packageInfo.versionCode.toLong()
                }
                map["apkSize"] = apkFile.length()
                map["framework"] = detectFramework(apkFile)
                map["icon"] = getIconBase64(appInfo.loadIcon(pm))
                map["isSystemApp"] = isSystemApp
                map["installTime"] = packageInfo.firstInstallTime
                map["updateTime"] = packageInfo.lastUpdateTime
                
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    map["minSdkVersion"] = appInfo.minSdkVersion
                } else {
                    map["minSdkVersion"] = 0
                }
                map["targetSdkVersion"] = appInfo.targetSdkVersion

                val permissionsList = packageInfo.requestedPermissions?.toList() ?: emptyList<String>()
                map["permissions"] = permissionsList

                appList.add(map)
            } catch (e: Exception) {
                // Silently skip if there's an error scanning a specific app
                continue
            }
        }

        return appList
    }

    private fun detectFramework(apkFile: File): String {
        try {
            ZipFile(apkFile).use { zip ->
                val entries = zip.entries()
                
                while (entries.hasMoreElements()) {
                    val entryName = entries.nextElement().name
                    
                    if (entryName.contains("libflutter.so") || entryName.startsWith("assets/flutter_assets/")) {
                        return "Flutter"
                    }
                    if (entryName.contains("libreactnativejni.so") || entryName.endsWith("assets/index.android.bundle")) {
                        return "React Native"
                    }
                    if (entryName.contains("libmono-android.so") || entryName.startsWith("assemblies/") && entryName.endsWith(".dll")) {
                        return "Xamarin"
                    }
                    if (entryName.endsWith("assets/www/cordova.js")) {
                        return "Cordova/Ionic"
                    }
                    if (entryName.contains("libunity.so") || entryName.startsWith("assets/bin/Data/")) {
                        return "Unity"
                    }
                    if (entryName.contains("liblynx.so") || entryName.contains("liblynxcore.so")) {
                        return "Lynx"
                    }
                }
            }
        } catch (e: Exception) {
            // Ignore zip errors, fallback to Native
        }
        return "Native"
    }

    private fun getIconBase64(drawable: Drawable): String? {
        val bitmap: Bitmap
        if (drawable is BitmapDrawable) {
            if (drawable.bitmap != null) {
                bitmap = drawable.bitmap
            } else {
                return null
            }
        } else {
            if (drawable.intrinsicWidth <= 0 || drawable.intrinsicHeight <= 0) {
                bitmap = Bitmap.createBitmap(1, 1, Bitmap.Config.ARGB_8888)
            } else {
                bitmap = Bitmap.createBitmap(drawable.intrinsicWidth, drawable.intrinsicHeight, Bitmap.Config.ARGB_8888)
            }
            val canvas = Canvas(bitmap)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
        }
        
        val scaledBitmap = Bitmap.createScaledBitmap(bitmap, 48, 48, true)
        val outputStream = ByteArrayOutputStream()
        scaledBitmap.compress(Bitmap.CompressFormat.PNG, 100, outputStream)
        return Base64.encodeToString(outputStream.toByteArray(), Base64.NO_WRAP)
    }
}
