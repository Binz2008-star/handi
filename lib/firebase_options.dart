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
        throw UnsupportedError(
          'iOS platform not configured yet. Run flutterfire configure.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS not configured.');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows not configured.');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux not configured.');
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBousBWSQH2jFyr1NpPrG8dJfNboNBEZjc',
    appId: '1:395108632258:web:cfed533bdff435d4e05d5b',
    messagingSenderId: '395108632258',
    projectId: 'handi-app-419a3',
    authDomain: 'handi-app-419a3.firebaseapp.com',
    storageBucket: 'handi-app-419a3.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDNSE2KZH5X_JGNBC2W-kheoXC700WoE6w',
    appId: '1:395108632258:android:b4726d7c7a0f2581e05d5b',
    messagingSenderId: '395108632258',
    projectId: 'handi-app-419a3',
    storageBucket: 'handi-app-419a3.firebasestorage.app',
  );
}
