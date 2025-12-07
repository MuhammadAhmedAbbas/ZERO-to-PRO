// Minimal placeholder for Firebase options used during development.
// IMPORTANT: Replace these values by running `flutterfire configure`
// or by copying the generated `firebase_options.dart` from your Firebase project.

import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions _default = FirebaseOptions(
    apiKey: 'FAKE_API_KEY_FOR_DEV',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-project',
    authDomain: '',
    storageBucket: '',
    measurementId: '',
    databaseURL: '',
  );

  static FirebaseOptions get currentPlatform => _default;
}
