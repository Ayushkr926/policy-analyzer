import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../provider/userprovider.dart';

class _T {
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const cardBorder = Color(0xFF2A3045);
  static const orange = Color(0xFFFF6B1A);
  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const textMuted = Color(0xFF4A5168);
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController roleController;
  late TextEditingController bioController;

  File? _pickedImage;
  Uint8List? _pickedImageBytes; // for preview
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    nameController = TextEditingController(text: user.name);
    roleController = TextEditingController(text: user.role);
    bioController = TextEditingController(text: user.bio);
  }

  @override
  void dispose() {
    nameController.dispose();
    roleController.dispose();
    bioController.dispose();
    super.dispose();
  }

  // ─── Pick image (compressed to keep base64 small) ─────────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,   // small size → small base64 → fits in Firestore 1MB doc
      maxHeight: 400,
      imageQuality: 60,
    );
    if (picked != null) {
      final file = File(picked.path);
      final bytes = await file.readAsBytes();
      setState(() {
        _pickedImage = file;
        _pickedImageBytes = bytes;
      });
    }
  }

  // ─── Save profile to Firestore ─────────────────────────────────────────────
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final provider = context.read<UserProvider>();

      // Upload photo as base64 if a new one was picked
      if (_pickedImage != null) {
        await provider.uploadProfilePhoto(_pickedImage!);
      }

      // Save text fields
      await provider.updateUserInfo(
        name: nameController.text.trim(),
        role: roleController.text.trim(),
        bio: bioController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Profile updated ✅',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green.withOpacity(0.85),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to update: $e',
            style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ─── Build avatar preview ──────────────────────────────────────────────────
  ImageProvider? _avatarImage(UserModel user) {
    if (_pickedImageBytes != null) return MemoryImage(_pickedImageBytes!);
    if (user.photoBase64 != null && user.photoBase64!.isNotEmpty) {
      return MemoryImage(base64Decode(user.photoBase64!));
    }
    if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
      return NetworkImage(user.photoUrl!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Edit Profile',
            style: TextStyle(color: _T.textPrimary, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _T.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                        color: _T.orange, strokeWidth: 2))
                : const Text('Save',
                    style: TextStyle(
                        color: _T.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ─── Avatar ────────────────────────────────────────────────
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: _T.orange.withOpacity(0.5), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF1E2330),
                        backgroundImage: _avatarImage(user),
                        child: _avatarImage(user) == null
                            ? Text(
                                user.name.isNotEmpty
                                    ? user.name[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                    fontSize: 40,
                                    color: _T.orange,
                                    fontWeight: FontWeight.bold))
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                            color: _T.orange, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _pickedImageBytes != null
                    ? 'New photo selected — tap Save to upload'
                    : 'Tap to change profile photo',
                style: TextStyle(
                    color: _pickedImageBytes != null
                        ? _T.orange
                        : _T.textSecondary,
                    fontSize: 12),
              ),
              const SizedBox(height: 32),

              // ─── Email (read-only) ──────────────────────────────────
              _buildFieldLabel('Email (cannot be changed)'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: _T.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _T.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined,
                        color: _T.textSecondary, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(user.email,
                          style: const TextStyle(
                              color: _T.textSecondary, fontSize: 14)),
                    ),
                    const Icon(Icons.lock_outline,
                        color: _T.textMuted, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildFieldLabel('Full Name'),
              _buildTextField(
                controller: nameController,
                hint: 'Enter your full name',
                icon: Icons.person_outline_rounded,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 20),

              _buildFieldLabel('Professional Role'),
              _buildTextField(
                controller: roleController,
                hint: 'e.g. Senior Policy Analyst',
                icon: Icons.work_outline_rounded,
              ),
              const SizedBox(height: 20),

              _buildFieldLabel('Bio'),
              _buildTextField(
                controller: bioController,
                hint: 'Tell us about your focus',
                icon: Icons.info_outline_rounded,
                maxLines: 4,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(label,
            style: const TextStyle(
                color: _T.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(color: _T.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _T.textMuted, fontSize: 14),
        prefixIcon: Icon(icon, color: _T.textSecondary, size: 20),
        filled: true,
        fillColor: _T.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _T.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _T.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _T.orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
