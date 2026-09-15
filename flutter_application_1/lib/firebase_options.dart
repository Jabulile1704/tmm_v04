// File generated from the Firebase config for project tiro-mo-mangaung-23d27.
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
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCyExp7JbkzKHXPplcvU46jm4PMvngIxWE',
    appId: '1:449651110923:android:a55fffd1d5ef890b3fc30e',
    messagingSenderId: '449651110923',
    projectId: 'tiro-mo-mangaung-23d27',
    storageBucket: 'tiro-mo-mangaung-23d27.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAkhxQHX8bs-yVW7et9S7R_5Iiit9Aje-c',
    appId: '1:449651110923:ios:9cfe4b7174b39d283fc30e',
    messagingSenderId: '449651110923',
    projectId: 'tiro-mo-mangaung-23d27',
    storageBucket: 'tiro-mo-mangaung-23d27.firebasestorage.app',
    iosBundleId: 'com.jabulile.tiromomangaung',
  );
}
