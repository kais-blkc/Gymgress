package com.gymgress.gymgress

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Ключи совпадают с lib/features/settings/app_icon.dart. Первый — иконка по умолчанию.
    private val icons = listOf("Classic", "Dumbbell", "Kettlebell", "ShakerBottle", "ProgressChart", "Checklist", "Athlete")

    private fun alias(key: String) = ComponentName(packageName, "$packageName.Icon$key")

    private fun current(): String =
        icons.firstOrNull {
            packageManager.getComponentEnabledSetting(alias(it)) == PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } ?: icons.first()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gymgress/app_icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> result.success(current())
                    "set" -> {
                        val key = call.arguments as? String
                        if (key == null || key !in icons) {
                            result.error("bad_icon", "Unknown icon $key", null)
                            return@setMethodCallHandler
                        }
                        // Сначала включаем новый алиас, потом выключаем остальные —
                        // иначе на мгновение не будет ни одной иконки.
                        packageManager.setComponentEnabledSetting(
                            alias(key), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
                        for (other in icons.filter { it != key }) {
                            packageManager.setComponentEnabledSetting(
                                alias(other), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
