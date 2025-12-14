import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: //"use ur own api ",
    authDomain: "project-street-fa731.firebaseapp.com",
    projectId: "project-street-fa731",
    storageBucket: "project-street-fa731.firebasestorage.app",
    messagingSenderId: "129588229251",
    appId: "1:129588229251:web:9aee2224cb76276f5a17b6",
  );
}
