package com.localmind.localmind

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.system.Os
import android.system.OsConstants
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.localmind/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceInfo" -> result.success(collectDeviceInfo())
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.localmind/downloads")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateDownloadNotification" -> {
                        val active = call.argument<Boolean>("active") ?: false
                        val title = call.argument<String>("title") ?: "Downloading model"
                        val subtitle = call.argument<String>("subtitle") ?: ""
                        val progress = call.argument<Int>("progress") ?: 0
                        try {
                            DownloadForegroundService.update(
                                this,
                                active,
                                title,
                                subtitle,
                                progress,
                            )
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("SERVICE_ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun collectDeviceInfo(): Map<String, Any> {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)

        val stat = StatFs(Environment.getDataDirectory().path)
        val totalStorage = stat.blockCountLong * stat.blockSizeLong
        val availableStorage = stat.availableBlocksLong * stat.blockSizeLong

        val socName = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            Build.SOC_MODEL.takeIf { it.isNotBlank() && it != Build.UNKNOWN } ?: Build.HARDWARE
        } else {
            Build.HARDWARE
        }

        val pageSize = try {
            Os.sysconf(OsConstants._SC_PAGESIZE)
        } catch (_: Exception) {
            4096L
        }

        return mapOf(
            "deviceModel" to "${Build.MANUFACTURER} ${Build.MODEL}".trim(),
            "socName" to socName,
            "cpuAbi" to (Build.SUPPORTED_ABIS.firstOrNull() ?: "unknown"),
            "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
            "cpuCores" to Runtime.getRuntime().availableProcessors(),
            "totalRamBytes" to memInfo.totalMem,
            "availableRamBytes" to memInfo.availMem,
            "lowMemoryThresholdBytes" to memInfo.threshold,
            "totalStorageBytes" to totalStorage,
            "availableStorageBytes" to availableStorage,
            "androidVersion" to Build.VERSION.RELEASE,
            "sdkInt" to Build.VERSION.SDK_INT,
            "lowMemory" to memInfo.lowMemory,
            "pageSizeBytes" to pageSize,
        )
    }
}
