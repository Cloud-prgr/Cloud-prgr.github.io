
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
      default:
        throw UnsupportedError(
          'Firebase is not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC4W9MF5UeWLwYhYNE8qYYN0D68e4ar6OM',
    appId: '1:1094977056812:web:512c40d2f852e51f066189',
    messagingSenderId: '1094977056812',
    projectId: 'login-41fa5',
    authDomain: 'login-41fa5.firebaseapp.com',
    databaseURL: 'https://login-41fa5-default-rtdb.firebaseio.com',
    storageBucket: 'login-41fa5.firebasestorage.app',
    measurementId: 'G-LV806B6HXV',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB_M0p4aBN0PCge95xcAaTLMGqppd0jLhk',
    appId: '1:1094977056812:android:8fc098ed9fe6c0d3066189',
    messagingSenderId: '1094977056812',
    projectId: 'login-41fa5',
    databaseURL: 'https://login-41fa5-default-rtdb.firebaseio.com',
    storageBucket: 'login-41fa5.firebasestorage.app',
  );
}
