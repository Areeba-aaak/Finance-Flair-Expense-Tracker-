// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyCuJv7z-ZfH7tzmxuno2S0Xb9aeBNRyjv8",
        authDomain: "financeflair-f102d.firebaseapp.com",
        projectId: "financeflair-f102d",
        storageBucket: "financeflair-f102d.firebasestorage.app",
        messagingSenderId: "302318841030",
        appId: "1:302318841030:web:ae4b2c7016f90d6ba4fbc7",
        measurementId: "G-P2T1GMG4YM",
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: "AIzaSyCuJv7z-ZfH7tzmxuno2S0Xb9aeBNRyjv8",
          authDomain: "financeflair-f102d.firebaseapp.com",
          projectId: "financeflair-f102d",
          storageBucket: "financeflair-f102d.firebasestorage.app",
          messagingSenderId: "302318841030",
          appId: "1:302318841030:web:ae4b2c7016f90d6ba4fbc7",
          measurementId: "G-P2T1GMG4YM",
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}