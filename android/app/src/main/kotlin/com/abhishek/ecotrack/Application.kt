package com.abhishek.ecotrack

import io.flutter.app.FlutterApplication
import com.google.firebase.FirebaseApp

class Application : FlutterApplication() {
    override fun onCreate() {
        super.onCreate()
        FirebaseApp.initializeApp(this)
    }
}