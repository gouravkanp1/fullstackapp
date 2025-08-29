import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../services/api_service.dart';

/// Mobile Google sign-in: obtains Firebase ID token and exchanges it with backend.
Future<Map<String, dynamic>> signInWithGoogle(BuildContext context) async {
  try {
    final google = GoogleSignIn.instance;

    GoogleSignInAccount? account;
    try {
      // Use the new API: authenticate with an optional scope hint.
      account = await google.authenticate(scopeHint: ['email']);
    } on Exception catch (err) {
      // Fallback: try a lightweight authentication attempt which may return null
      try {
        final Future<GoogleSignInAccount?>? maybeAccount = google
            .attemptLightweightAuthentication();
        if (maybeAccount != null) {
          account = await maybeAccount;
        }
      } catch (_) {
        return {'success': false, 'message': 'Google sign-in failed: $err'};
      }
    }

    if (account == null) {
      return {'success': false, 'message': 'User cancelled Google sign-in'};
    }

    final googleAuth = account.authentication;
    // Try to obtain an access token for Firebase credential. The
    // GoogleSignInAuthentication only contains an idToken; accessToken may
    // be obtained via the authorization client.
    String? accessToken;
    try {
      final authClient = account.authorizationClient;
      final clientAuth = await authClient.authorizationForScopes(['email']);
      accessToken = clientAuth?.accessToken;
    } catch (_) {
      accessToken = null;
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await FirebaseAuth.instance.signInWithCredential(
      credential,
    );
    final idToken = await userCredential.user?.getIdToken();
    if (idToken == null) {
      return {'success': false, 'message': 'Failed to obtain ID token'};
    }

    final api = ApiService();
    final resp = await api.socialLoginWithFirebase(idToken);
    return resp;
  } catch (e) {
    return {'success': false, 'message': 'Google sign-in error: $e'};
  }
}

/// Mobile Facebook sign-in: obtains access token and exchanges it with backend.
Future<Map<String, dynamic>> signInWithFacebook(BuildContext context) async {
  try {
    final result = await FacebookAuth.instance.login();
    if (result.status != LoginStatus.success) {
      return {
        'success': false,
        'message': 'Facebook sign-in failed or cancelled',
      };
    }
    final accessToken = result.accessToken?.tokenString;
    if (accessToken == null) {
      return {
        'success': false,
        'message': 'Failed to obtain Facebook access token',
      };
    }

    // Create Firebase credential and sign in to Firebase, then exchange ID token
    final fbCredential = FacebookAuthProvider.credential(accessToken);
    final userCredential = await FirebaseAuth.instance.signInWithCredential(
      fbCredential,
    );
    final idToken = await userCredential.user?.getIdToken();
    if (idToken == null) {
      return {
        'success': false,
        'message': 'Failed to obtain ID token from Firebase',
      };
    }

    final api = ApiService();
    final resp = await api.socialLoginWithFirebase(idToken);
    return resp;
  } catch (e) {
    return {'success': false, 'message': 'Facebook sign-in error: $e'};
  }
}
