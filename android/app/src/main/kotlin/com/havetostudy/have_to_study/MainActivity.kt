package com.havetostudy.have_to_study

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine {
        return HaveToStudyEngineManager.ensureEngineStarted(applicationContext)
    }

    override fun shouldDestroyEngineWithHost(): Boolean {
        return false
    }
}
