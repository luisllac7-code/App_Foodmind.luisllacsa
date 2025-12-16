import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return windows;
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDsURXyfC26q-T7_ZlW1_dbOkJuMdcSU64',
    appId: '1:672523775051:web:74c20d119c91693855b1ce',
    messagingSenderId: '672523775051',
    projectId: 'flutterapp-2de7f',
    authDomain: 'flutterapp-2de7f.firebaseapp.com',
    storageBucket: 'flutterapp-2de7f.firebasestorage.app',
    measurementId: 'G-6SJB2L9L9T',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAFkhptgTtn6_MxE6Zk5HL1Kzm6098k4yc',
    appId: '1:672523775051:android:559ecfda545ab73e55b1ce',
    messagingSenderId: '672523775051',
    projectId: 'flutterapp-2de7f',
    storageBucket: 'flutterapp-2de7f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAxohjHKZDgH5cE4sPGKOgkIivTjKNpqpg',
    appId: '1:672523775051:ios:725d5c32f70777f155b1ce',
    messagingSenderId: '672523775051',
    projectId: 'flutterapp-2de7f',
    storageBucket: 'flutterapp-2de7f.firebasestorage.app',
    iosBundleId: 'com.example.foodmindIntegrador',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAxohjHKZDgH5cE4sPGKOgkIivTjKNpqpg',
    appId: '1:672523775051:ios:725d5c32f70777f155b1ce',
    messagingSenderId: '672523775051',
    projectId: 'flutterapp-2de7f',
    storageBucket: 'flutterapp-2de7f.firebasestorage.app',
    iosBundleId: 'com.example.foodmindIntegrador',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDsURXyfC26q-T7_ZlW1_dbOkJuMdcSU64',
    appId: '1:672523775051:web:24948b68e791774655b1ce',
    messagingSenderId: '672523775051',
    projectId: 'flutterapp-2de7f',
    authDomain: 'flutterapp-2de7f.firebaseapp.com',
    storageBucket: 'flutterapp-2de7f.firebasestorage.app',
    measurementId: 'G-T4BLLN4BVK',
  );
}
