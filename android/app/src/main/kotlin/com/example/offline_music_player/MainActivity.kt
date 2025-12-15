package com.example.offline_music_player

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Đăng ký toàn bộ plugin Flutter
        GeneratedPluginRegistrant.registerWith(flutterEngine)
    }
}
