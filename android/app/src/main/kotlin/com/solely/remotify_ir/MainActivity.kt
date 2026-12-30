package com.solely.remotify_ir

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        IrBlasterChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        IntegrityChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }
}
