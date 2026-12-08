package dev.bf.climatecontrol

import android.Manifest.permission.ACCESS_COARSE_LOCATION
import android.Manifest.permission.ACCESS_FINE_LOCATION
import android.content.Intent
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.location.LocationManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when {
                    call.method == "settings" -> {
                        startActivity(settingsIntent())
                        result.success(null)
                    }
                    hasPreciseLocation() -> result.success(status())
                    else -> {
                        pending = result
                        requestPermissions(
                            arrayOf(ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION),
                            LOCATION_REQUEST,
                        )
                    }
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == LOCATION_REQUEST) {
            pending?.success(status())
            pending = null
        }
    }

    private fun settingsIntent() =
        if (locationOn()) {
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            )
        } else {
            Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
        }

    private fun hasPreciseLocation() =
        checkSelfPermission(ACCESS_FINE_LOCATION) == PERMISSION_GRANTED

    private fun locationOn() =
        (getSystemService(LOCATION_SERVICE) as LocationManager).let {
            it.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                it.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        }

    private fun status() = mapOf("precise" to hasPreciseLocation(), "on" to locationOn())

    private companion object {
        const val CHANNEL = "climate_control/location"
        const val LOCATION_REQUEST = 7301
    }
}
