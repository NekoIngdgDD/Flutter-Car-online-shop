import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
    apiKey: "AIzaSyD2bL0MJk1Q5TI_sSNDGflJTKTn5jT059g",
  authDomain: "project-street-fa731.firebaseapp.com",
  projectId: "project-street-fa731",
  storageBucket: "project-street-fa731.firebasestorage.app",
  messagingSenderId: "129588229251",
  appId: "1:129588229251:web:9aee2224cb76276f5a17b6"
);
}