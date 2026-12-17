package com.gymgress.gymgress

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Ключи совпадают с lib/features/settings/app_icon.dart. Первый — иконка по умолчанию.
    private val icons = listOf("Dumbbell", "Kettlebell", "ShakerBottle", "ProgressChart", "Checklist", "Athlete")

    private fun alias(key: String) = ComponentName(packageName, "$packageName.Icon$key")

    // DEFAULT — значение из манифеста: там включён только первый алиас.
    private fun isOn(key: String) = when (packageManager.getComponentEnabledSetting(alias(key))) {
        PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
        PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> key == icons.first()
        else -> false
    }

    private fun current(): String = icons.firstOrNull { isOn(it) } ?: icons.first()

    private fun select(key: String) {
        // Сначала включаем новый алиас, потом выключаем остальные —
        // иначе на мгновение не будет ни одной иконки.
        packageManager.setComponentEnabledSetting(
            alias(key), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
        for (other in icons.filter { it != key }) {
            packageManager.setComponentEnabledSetting(
                alias(other), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Если включённый алиас пропал (убрали в обновлении) — иконки не будет вовсе.
        if (icons.none { isOn(it) }) select(icons.first())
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
                        select(key)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
