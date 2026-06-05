import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: AdminColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SettingTile(
            title: 'Maintenance Mode',
            subtitle: 'Disable public access to the platform',
            trailing: Switch(value: false, onChanged: (v) {}),
          ),
          _SettingTile(
            title: 'Email Notifications',
            subtitle: 'Configure system alert emails',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          _SettingTile(
            title: 'API Configuration',
            subtitle: 'Manage backend environment variables',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const SizedBox(height: 32),
          Text('App Version: 1.0.0 (Stable)', style: AppTextStyles.bodySmall(), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: ListTile(
        title: Text(title, style: AppTextStyles.bodyMedium(color: AdminColors.textPrimary)),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall()),
        trailing: trailing,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
