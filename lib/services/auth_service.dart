import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firestore_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn();
  static final FirestoreService _firestoreService = FirestoreService();

  // ─── Stream ───────────────────────────────────────────────────────────────
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── Current User ─────────────────────────────────────────────────────────
  static User? get currentUser => _auth.currentUser;

  // ─── Email / Password Sign In ─────────────────────────────────────────────
  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // ─── Email / Password Sign Up ─────────────────────────────────────────────
  static Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // Update Firebase display name
    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();

    // Save full profile to Firestore
    await _firestoreService.saveUserProfile(
      uid: credential.user!.uid,
      data: {
        'uid': credential.user!.uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': 'Policy Analyst',
        'bio': 'Passionate about understanding government policies.',
        'photoUrl': null,
        'createdAt': DateTime.now().toIso8601String(),
        'provider': 'email',
      },
    );

    return credential;
  }

  // ─── Google Sign In / Sign Up ─────────────────────────────────────────────
  static Future<UserCredential?> signInWithGoogle() async {
    // Trigger the authentication flow
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // User cancelled

    // Obtain auth details from the request
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Sign in to Firebase with the Google credential
    final userCredential = await _auth.signInWithCredential(credential);

    // If new user, save profile to Firestore
    if (userCredential.additionalUserInfo?.isNewUser == true) {
      await _firestoreService.saveUserProfile(
        uid: userCredential.user!.uid,
        data: {
          'uid': userCredential.user!.uid,
          'name': userCredential.user!.displayName ?? 'Google User',
          'email': userCredential.user!.email ?? '',
          'role': 'Policy Analyst',
          'bio': 'Passionate about understanding government policies.',
          'photoUrl': userCredential.user!.photoURL,
          'createdAt': DateTime.now().toIso8601String(),
          'provider': 'google',
        },
      );
    }

    return userCredential;
  }

  // ─── Forgot Password ──────────────────────────────────────────────────────
  static Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ─── Sign Out ─────────────────────────────────────────────────────────────
  static Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // ─── Error Message Helper ─────────────────────────────────────────────────
  static String getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
