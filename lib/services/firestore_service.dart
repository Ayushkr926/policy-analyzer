import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Save user profile (on first sign-up) ─────────────────────────────────
  Future<void> saveUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // ─── Load user profile from Firestore ─────────────────────────────────────
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  // ─── Update user profile fields ───────────────────────────────────────────
  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    // Use set+merge so it creates the doc if it doesn't exist yet
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // ─── Convert image file → Base64 string and save to Firestore ─────────────
  Future<String> saveProfilePhotoAsBase64({
    required String uid,
    required File imageFile,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final base64String = base64Encode(bytes);

    await _db.collection('users').doc(uid).set({
      'photoBase64': base64String,
      'photoUrl': null,
    }, SetOptions(merge: true));

    return base64String;
  }
}
