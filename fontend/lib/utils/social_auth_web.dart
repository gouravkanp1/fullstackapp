import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firebase_options.dart';
import '../services/api_service.dart';

bool _isConfigured() {
  final opts = DefaultFirebaseOptions.web;
  return opts.apiKey != 'YOUR_API_KEY' && opts.projectId != 'YOUR_PROJECT_ID';
}

Future<Map<String, dynamic>> signInWithGoogle(BuildContext context) async {
  if (!_isConfigured()) {
    return {
      'success': false,
      'message':
          'Web Google sign-in is not configured. Fill `lib/firebase_options.dart` or run `flutterfire configure`.',
    };
  }

  try {
    final provider = GoogleAuthProvider();
    final result = await FirebaseAuth.instance.signInWithPopup(provider);
    final idToken = await result.user?.getIdToken();
    if (idToken == null) {
      return {'success': false, 'message': 'Failed to obtain ID token'};
    }
    final api = ApiService();
    return await api.socialLoginWithFirebase(idToken);
  } catch (e) {
    final msg = e.toString();
    if (msg.contains('invalid-continue-url') ||
        msg.contains('invalid_continue_url')) {
      return {
        'success': false,
        'message':
            'Web Google sign-in error: invalid continue URL.\n'
            'Fix: In the Firebase Console -> Authentication -> Sign-in method -> Authorized domains, add `localhost` (and your hosting domain).\n'
            'Also ensure you registered a Web app in Firebase and pasted its config into `lib/firebase_options.dart` (use the web `appId`, not the Android one).',
      };
    }
    return {'success': false, 'message': 'Web Google sign-in error: $e'};
  }
}

Future<Map<String, dynamic>> signInWithFacebook(BuildContext context) async {
  if (!_isConfigured()) {
    return {
      'success': false,
      'message':
          'Web Facebook sign-in is not configured. Fill `lib/firebase_options.dart` or run `flutterfire configure`.',
    };
  }

  try {
    final provider = FacebookAuthProvider();
    final result = await FirebaseAuth.instance.signInWithPopup(provider);
    final idToken = await result.user?.getIdToken();
    if (idToken == null) {
      return {'success': false, 'message': 'Failed to obtain ID token'};
    }
    final api = ApiService();
    return await api.socialLoginWithFirebase(idToken);
  } catch (e) {
    final msg = e.toString();
    if (msg.contains('invalid-continue-url') ||
        msg.contains('invalid_continue_url')) {
      return {
        'success': false,
        'message':
            'Web Facebook sign-in error: invalid continue URL.\n'
            'Fix: In the Firebase Console -> Authentication -> Sign-in method -> Authorized domains, add `localhost` (and your hosting domain).\n'
            'Also ensure you registered a Web app in Firebase and pasted its config into `lib/firebase_options.dart` (use the web `appId`, not the Android one).\n'
            'If using Facebook, add the OAuth redirect URI `https://${DefaultFirebaseOptions.web.authDomain}/__/auth/handler` to your Facebook App settings (Valid OAuth Redirect URIs).',
      };
    }
    return {'success': false, 'message': 'Web Facebook sign-in error: $e'};
  }
}
