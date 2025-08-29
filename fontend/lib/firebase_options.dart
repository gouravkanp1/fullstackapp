// GENERATED FILE (manually created template)
// To finish Firebase setup for web, either:
// 1) Run `flutterfire configure` which will overwrite this file with
//    correct values for your Firebase project, OR
// 2) Replace the placeholder strings below with values from your
//    Firebase console (Project settings -> Web app).
import 'package:firebase_core/firebase_core.dart';



import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => web;

  // Web configuration - replace the placeholder values with your project's
  // settings (or run `flutterfire configure` to generate this file).
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDSiB853wkc-J8yqHwi9_U2QSgmT9g3NH8',
    // Set the authDomain to your project's Firebase Auth domain.
    // For example: 'your-project-id.firebaseapp.com'
    // This must match the configured authorized domains in the Firebase Console.
    authDomain: 'fullstackapp-6cc12.firebaseapp.com',
    projectId: 'fullstackapp-6cc12',
    // storageBucket usually follows <projectId>.appspot.com
    storageBucket: 'fullstackapp-6cc12.appspot.com',
    messagingSenderId: '893000093281',
    // IMPORTANT: Replace the appId below with your web app's ID (it starts with
    // '1:<number>:web:<hex>'). The current value was Android-specific and
    // will cause web auth issues.
    appId: '1:893000093281:web:REPLACE_WITH_YOUR_WEB_APP_ID',
    // Optional: replace with your measurementId if you use analytics
    measurementId: 'G-REPLACE_ME',
  );
}
