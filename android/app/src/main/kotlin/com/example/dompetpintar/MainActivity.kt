package com.example.dompetpintar

import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dompetpintar/laporan")
            .setMethodCallHandler { call, result ->
                val laporan = call.arguments as? String
                if (call.method != "bagikan") {
                    result.notImplemented()
                } else if (laporan.isNullOrBlank()) {
                    result.error("LAPORAN_KOSONG", "Laporan belum tersedia.", null)
                } else {
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, laporan)
                    }
                    try {
                        startActivity(Intent.createChooser(intent, "Bagikan laporan"))
                        result.success(null)
                    } catch (_: ActivityNotFoundException) {
                        result.error("GAGAL_BAGIKAN", "Menu berbagi tidak tersedia.", null)
                    }
                }
            }
    }
}
