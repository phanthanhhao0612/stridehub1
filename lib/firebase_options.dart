// TODO: This file should be generated using FlutterFire CLI
// Run: flutter packages pub global activate flutterfire_cli
// Then: flutterfire configure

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAb25hCgcp0rz46nkI8dwkFoZ8QqcGls_c',
    appId: '1:291910993808:web:334aebc98e327b94d9d515',
    messagingSenderId: '291910993808',
    projectId: 'trendysteps-223f9',
    authDomain: 'trendysteps-223f9.firebaseapp.com',
    storageBucket: 'trendysteps-223f9.firebasestorage.app',
    measurementId: 'G-1CQ6RYBEZ3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBK-aYrbVMeJAEIP90wDAw1WQe2aSCVcJo',
    appId: '1:291910993808:android:e92959ca16056ac6d9d515',
    messagingSenderId: '291910993808',
    projectId: 'trendysteps-223f9',
    storageBucket: 'trendysteps-223f9.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDz_W4bBIEtILTV65uQOD4Juzhs-iJGy1s',
    appId: '1:291910993808:ios:c38e18babab14b1ad9d515',
    messagingSenderId: '291910993808',
    projectId: 'trendysteps-223f9',
    storageBucket: 'trendysteps-223f9.firebasestorage.app',
    iosBundleId: 'com.example.stridehub',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDz_W4bBIEtILTV65uQOD4Juzhs-iJGy1s',
    appId: '1:291910993808:ios:c38e18babab14b1ad9d515',
    messagingSenderId: '291910993808',
    projectId: 'trendysteps-223f9',
    storageBucket: 'trendysteps-223f9.firebasestorage.app',
    iosBundleId: 'com.example.stridehub',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAb25hCgcp0rz46nkI8dwkFoZ8QqcGls_c',
    appId: '1:291910993808:web:595da55b2f1a2e4ed9d515',
    messagingSenderId: '291910993808',
    projectId: 'trendysteps-223f9',
    authDomain: 'trendysteps-223f9.firebaseapp.com',
    storageBucket: 'trendysteps-223f9.firebasestorage.app',
    measurementId: 'G-MGW4GRRKY8',
  );
}
