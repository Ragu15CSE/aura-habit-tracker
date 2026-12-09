// File generated for Aura Habit Tracker Firebase options.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDyhva4HJEUfTvtSgn7ckinx01G_pe-dw0',
    appId: '1:459830509877:web:2ffdb2b38f06f14aa54c7c',
    messagingSenderId: '459830509877',
    projectId: 'aura-habit-tracker-aeb37',
    authDomain: 'aura-habit-tracker-aeb37.firebaseapp.com',
    storageBucket: 'aura-habit-tracker-aeb37.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDyhva4HJEUfTvtSgn7ckinx01G_pe-dw0',
    appId: '1:459830509877:android:2ffdb2b38f06f14aa54c7c',
    messagingSenderId: '459830509877',
    projectId: 'aura-habit-tracker-aeb37',
    storageBucket: 'aura-habit-tracker-aeb37.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDyhva4HJEUfTvtSgn7ckinx01G_pe-dw0',
    appId: '1:459830509877:ios:2ffdb2b38f06f14aa54c7c',
    messagingSenderId: '459830509877',
    projectId: 'aura-habit-tracker-aeb37',
    storageBucket: 'aura-habit-tracker-aeb37.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDyhva4HJEUfTvtSgn7ckinx01G_pe-dw0',
    appId: '1:459830509877:ios:2ffdb2b38f06f14aa54c7c',
    messagingSenderId: '459830509877',
    projectId: 'aura-habit-tracker-aeb37',
    storageBucket: 'aura-habit-tracker-aeb37.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDyhva4HJEUfTvtSgn7ckinx01G_pe-dw0',
    appId: '1:459830509877:web:2ffdb2b38f06f14aa54c7c',
    messagingSenderId: '459830509877',
    projectId: 'aura-habit-tracker-aeb37',
    authDomain: 'aura-habit-tracker-aeb37.firebaseapp.com',
    storageBucket: 'aura-habit-tracker-aeb37.firebasestorage.app',
  );
}
