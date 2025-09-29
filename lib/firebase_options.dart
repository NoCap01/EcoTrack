import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBPQzAQR3TE0j3Rpb0-H0Tcx6w5MpME4-U',
    appId: '1:1097349204245:web:8f31b962da6d834511011c',
    messagingSenderId: '1097349204245',
    projectId: 'my-ecotrack',
    authDomain: 'my-ecotrack.firebaseapp.com',
    storageBucket: 'my-ecotrack.appspot.com',
    measurementId: 'G-T5H0H8CG1X',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAZz9852lh_Bqn3hdYlBixUpx5OOaWT7Ho',
    appId: '1:1097349204245:android:cae64d4de120e05e11011c',
    messagingSenderId: '1097349204245',
    projectId: 'my-ecotrack',
    storageBucket: 'my-ecotrack.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDE3hbK0WhajPZbzP4F5jVaK0BApM3WWkA',
    appId: '1:1097349204245:ios:7c39a2a12cbb405c11011c',
    messagingSenderId: '1097349204245',
    projectId: 'my-ecotrack',
    storageBucket: 'my-ecotrack.appspot.com',
    iosBundleId: 'com.example.ecoTrackNew',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDE3hbK0WhajPZbzP4F5jVaK0BApM3WWkA',
    appId: '1:1097349204245:ios:7c39a2a12cbb405c11011c',
    messagingSenderId: '1097349204245',
    projectId: 'my-ecotrack',
    storageBucket: 'my-ecotrack.appspot.com',
    iosBundleId: 'com.example.ecoTrackNew',
  );
}
