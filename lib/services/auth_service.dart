import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/services/firestore_service.dart';
import 'package:my_tool_shed/utils/logger.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  GoogleSignIn? _googleSignInInstance;

  bool get _usesNativeGoogleSignInPlugin =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  GoogleSignIn get _googleSignIn =>
      _googleSignInInstance ??= GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> refreshCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  Future<void> _ensureProfile(User? user) async {
    if (user == null) return;
    try {
      await CommunityService().ensureCurrentUserProfile(user);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to ensure user profile in Firestore', e, stackTrace);
    }
  }

  Future<UserCredential> signUpWithEmailAndPassword(
      String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _ensureProfile(credential.user);
    return credential;
  }

  Future<UserCredential> signInWithEmailAndPassword(
      String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _ensureProfile(credential.user);
    return credential;
  }

  Future<UserCredential?> signInWithGoogle() async {
    UserCredential credential;

    if (kIsWeb) {
      credential = await _auth.signInWithPopup(GoogleAuthProvider());
    } else if (_usesNativeGoogleSignInPlugin) {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null; // User cancelled
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final oauthCredential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      credential = await _auth.signInWithCredential(oauthCredential);
    } else {
      // Windows, macOS, Linux
      credential = await _auth.signInWithProvider(GoogleAuthProvider());
    }

    await _ensureProfile(credential.user);
    return credential;
  }

  Future<void> signOut() async {
    if (_usesNativeGoogleSignInPlugin) {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        AppLogger.warning('GoogleSignIn signOut warning: $e');
      }
    }
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Permanently deletes all user data in Firestore/Storage and deletes the Firebase Auth account.
  Future<void> deleteCurrentAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No signed-in user.');
    }

    await FirestoreService().deleteAllCurrentUserData();
    await user.delete();

    if (_usesNativeGoogleSignInPlugin) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
    }
  }

  static String describeAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Invalid email address format.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email address.';
        case 'weak-password':
          return 'Password is too weak (use at least 6 characters).';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        case 'popup-closed-by-user':
        case 'canceled':
          return 'Sign-in was cancelled.';
        default:
          return error.message ?? 'Authentication error (${error.code}).';
      }
    }
    return 'Authentication failed. Please try again.';
  }
}
