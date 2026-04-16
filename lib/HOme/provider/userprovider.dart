import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// UserModel
// ─────────────────────────────────────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String joinDate;
  final String bio;
  final String? photoUrl;      // Google/network URL (Google Sign-In)
  final String? photoBase64;   // Base64 from Firestore (email users)
  final bool isLoggedIn;

  UserModel({
    this.uid = '',
    required this.name,
    required this.email,
    required this.role,
    required this.joinDate,
    required this.bio,
    this.photoUrl,
    this.photoBase64,
    this.isLoggedIn = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? 'User',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Policy Analyst',
      joinDate: _formatDate(map['createdAt']),
      bio: map['bio'] ?? '',
      photoUrl: map['photoUrl'],
      photoBase64: map['photoBase64'],
      isLoggedIn: true,
    );
  }

  static String _formatDate(dynamic raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw.toString());
      const months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.toString();
    }
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
    String? joinDate,
    String? bio,
    String? photoUrl,
    String? photoBase64,
    bool? isLoggedIn,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      joinDate: joinDate ?? this.joinDate,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      photoBase64: photoBase64 ?? this.photoBase64,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UserProvider
// ─────────────────────────────────────────────────────────────────────────────
class UserProvider extends ChangeNotifier {
  static final UserModel _guest = UserModel(
    name: 'Guest',
    email: '',
    role: '',
    joinDate: '',
    bio: '',
    isLoggedIn: false,
  );

  UserModel _user = _guest;
  bool _isLoading = false;
  String? _errorMessage;

  final FirestoreService _firestoreService = FirestoreService();

  UserModel get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user.isLoggedIn;
  String? get errorMessage => _errorMessage;

  void init() {
    AuthService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _user = _guest;
        notifyListeners();
        return;
      }
      await _loadFromFirestore(firebaseUser.uid);
    });
  }

  Future<void> _loadFromFirestore(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _firestoreService.getUserProfile(uid);
      final firebaseUser = AuthService.currentUser;

      if (data != null) {
        _user = UserModel.fromMap(data);
      } else if (firebaseUser != null) {
        _user = UserModel(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? '',
          role: 'Policy Analyst',
          joinDate: '',
          bio: '',
          photoUrl: firebaseUser.photoURL,
          isLoggedIn: true,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reloadProfile() async {
    final uid = AuthService.currentUser?.uid;
    if (uid != null) await _loadFromFirestore(uid);
  }

  Future<void> updateUserInfo({
    String? name,
    String? role,
    String? bio,
  }) async {
    final uid = _user.uid;
    if (uid.isEmpty) return;

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (role != null) updates['role'] = role;
    if (bio != null) updates['bio'] = bio;

    await _firestoreService.updateUserProfile(uid: uid, data: updates);

    _user = _user.copyWith(name: name, role: role, bio: bio);
    notifyListeners();
  }

  // ─── Pick image → compress → encode base64 → save to Firestore ───────────
  Future<String?> uploadProfilePhoto(File imageFile) async {
    final uid = _user.uid;
    if (uid.isEmpty) return null;

    try {
      final base64String = await _firestoreService.saveProfilePhotoAsBase64(
        uid: uid,
        imageFile: imageFile,
      );
      _user = _user.copyWith(photoBase64: base64String);
      notifyListeners();
      return base64String;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> logout() async {
    await AuthService.signOut();
    _user = _guest;
    notifyListeners();
  }

  // Legacy shim
  Future<void> loadUser() async {}
}