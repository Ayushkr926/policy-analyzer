import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — matching the rest of the app's dark theme
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const cardBorder = Color(0xFF2A3045);
  static const orange = Color(0xFFFF6B1A);
  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pushNotifications = true;
  bool emailUpdates = false;
  bool biometricAuth = true;
  bool anonymousAnalytics = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Settings",
          style: TextStyle(color: _T.textPrimary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _T.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 10),
          _buildSectionHeader("Notifications"),
          _buildSettingsCard([
            _buildToggleItem(
              "Push Notifications",
              "Receive alerts about policy analysis",
              Icons.notifications_active_outlined,
              pushNotifications,
              (v) => setState(() => pushNotifications = v),
            ),
            _buildDivider(),
            _buildToggleItem(
              "Email Updates",
              "Get weekly fiscal insights",
              Icons.mail_outline_rounded,
              emailUpdates,
              (v) => setState(() => emailUpdates = v),
            ),
          ]),

          const SizedBox(height: 32),
          _buildSectionHeader("Security & Privacy"),
          _buildSettingsCard([
            _buildToggleItem(
              "Data Privacy Analytics",
              "Help us improve with anonymous data",
              Icons.privacy_tip_outlined,
              anonymousAnalytics,
              (v) => setState(() => anonymousAnalytics = v),
            ),
          ]),

          const SizedBox(height: 32),
          _buildSectionHeader("About & Legal"),
          _buildSettingsCard([
            _buildLinkItem("Privacy Policy", Icons.policy_outlined),
            _buildDivider(),
            _buildLinkItem("Terms of Service", Icons.gavel_rounded),
            _buildDivider(),
            _buildLinkItem("App Version", Icons.info_outline_rounded, trailing: "1.0.2"),
          ]),

          const SizedBox(height: 40),
          Center(
            child: Text(
              "Policy Intelligence v1.0.2 (Build 22)",
              style: TextStyle(color: _T.textSecondary.withOpacity(0.5), fontSize: 12),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: _T.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleItem(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _T.bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: _T.orange, size: 22),
      ),
      title: Text(title, style: const TextStyle(color: _T.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
      subtitle: Text(subtitle, style: const TextStyle(color: _T.textSecondary, fontSize: 12)),
      trailing: Switch.adaptive(
        value: value,
        activeColor: _T.orange,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildLinkItem(String title, IconData icon, {String? trailing}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _T.bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: _T.textSecondary, size: 22),
      ),
      title: Text(title, style: const TextStyle(color: _T.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
      trailing: trailing != null 
        ? Text(trailing, style: const TextStyle(color: _T.textSecondary, fontSize: 14))
        : const Icon(Icons.arrow_forward_ios_rounded, color: _T.textSecondary, size: 14),
      onTap: () {},
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(color: _T.cardBorder, height: 1),
    );
  }
}
