import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/userprovider.dart';
import '../../../Auth/screen/main_screen/auth_main_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const surfaceHigh = Color(0xFF1E2330);
  static const cardBorder = Color(0xFF2A3045);

  static const white = Color(0xFFFFFFFF);
  static const orange = Color(0xFFFF6B1A);
  static const orangeLight = Color(0xFFFF8C4A);
  static const orangeDim = Color(0x33FF6B1A);

  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const textMuted = Color(0xFF4A5168);

  static const error = Color(0xFFFF4D4D);

  static List<BoxShadow> get orangeGlowShadow => [
        BoxShadow(
          color: orange.withOpacity(0.38),
          blurRadius: 22,
          spreadRadius: -2,
          offset: const Offset(0, 6),
        ),
      ];
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profile',
          style: TextStyle(
              color: _T.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: _T.textPrimary, size: 22),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          // Loading state
          if (userProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: _T.orange),
            );
          }

          final user = userProvider.user;

          return RefreshIndicator(
            onRefresh: () => userProvider.reloadProfile(),
            color: _T.orange,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildAvatar(user),
                  const SizedBox(height: 24),
                  _buildUserInfo(user),
                  const SizedBox(height: 32),
                  _buildActionButtons(context, userProvider),
                  const SizedBox(height: 40),
                  _buildAccountInfo(user),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(UserModel user) {
    // Priority: base64 (from Firestore) → network URL (Google) → initials
    ImageProvider? imageProvider;
    if (user.photoBase64 != null && user.photoBase64!.isNotEmpty) {
      imageProvider = MemoryImage(base64Decode(user.photoBase64!));
    } else if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
      imageProvider = NetworkImage(user.photoUrl!);
    }

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          Container(
            width: 140, height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _T.orangeGlowShadow,
              gradient: SweepGradient(
                colors: [_T.orange, _T.orangeLight, _T.orange.withOpacity(0.5), _T.orange],
              ),
            ),
          ),
          // Inner border
          Container(
            width: 132, height: 132,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: _T.bg),
          ),
          // Avatar
          CircleAvatar(
            radius: 62,
            backgroundColor: _T.surfaceHigh,
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                        fontSize: 40, color: _T.orange, fontWeight: FontWeight.bold),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo(UserModel user) {
    return Column(
      children: [
        Text(
          user.name.isNotEmpty ? user.name : 'User',
          style: const TextStyle(
            color: _T.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        if (user.role.isNotEmpty)
          Text(
            user.role,
            style: const TextStyle(
              color: _T.orange,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        const SizedBox(height: 16),
        // Email badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _T.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _T.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.email_outlined,
                  color: _T.textSecondary, size: 14),
              const SizedBox(width: 8),
              Text(
                user.email.isNotEmpty ? user.email : 'No email',
                style: const TextStyle(color: _T.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
        if (user.bio.isNotEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              user.bio,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _T.textSecondary, fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, UserProvider userProvider) {
    return Row(
      children: [
        Expanded(
          child: _ProfileButton(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            icon: Icons.edit_note_rounded,
            label: 'Edit Profile',
            isPrimary: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ProfileButton(
            onTap: () async {
              await userProvider.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const Authscreen()),
                (route) => false,
              );
            },
            icon: Icons.logout_rounded,
            label: 'Logout',
            isPrimary: false,
            color: _T.error,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfo(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account Details',
          style: TextStyle(
              color: _T.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        if (user.joinDate.isNotEmpty)
          _InfoTile(
            icon: Icons.calendar_today_rounded,
            label: 'Member Since',
            value: user.joinDate,
            color: Colors.purpleAccent,
          ),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.verified_user_rounded,
          label: 'Account Status',
          value: 'Verified',
          color: Colors.greenAccent,
        ),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.shield_outlined,
          label: 'Account ID',
          value: user.uid.isNotEmpty
              ? '...${user.uid.substring(user.uid.length > 8 ? user.uid.length - 8 : 0)}'
              : '—',
          color: _T.orange,
        ),
      ],
    );
  }
}

// ─── Profile Button ──────────────────────────────────────────────────────────
class _ProfileButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String label;
  final bool isPrimary;
  final Color? color;

  const _ProfileButton({
    required this.onTap,
    required this.icon,
    required this.label,
    required this.isPrimary,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isPrimary ? (color ?? _T.orange) : _T.surface,
          borderRadius: BorderRadius.circular(12),
          border: isPrimary
              ? null
              : Border.all(color: color?.withOpacity(0.5) ?? _T.cardBorder),
          boxShadow: isPrimary ? _T.orangeGlowShadow : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isPrimary
                    ? Colors.white
                    : (color ?? _T.textPrimary),
                size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                  color: isPrimary ? Colors.white : (color ?? _T.textPrimary),
                  fontWeight: FontWeight.w700,
                  fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info Tile ───────────────────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: _T.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
          Text(value,
              style: const TextStyle(
                  color: _T.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
