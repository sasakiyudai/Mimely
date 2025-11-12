import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/repository_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
      });
    }
  }

  Future<void> _handleSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Sign Out',
          style: AppTextStyles.h3,
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Sign Out',
              style: AppTextStyles.button.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final authRepo = ref.read(authRepositoryProvider);
        await authRepo.signOut();
        if (mounted) {
          context.go('/auth/signin');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to sign out: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTextStyles.h2,
        ),
        elevation: 0,
        backgroundColor: AppColors.surface,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Account Section
          _buildSectionHeader('Account'),
          _buildListTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {
              context.pop(); // Close settings first
              // Navigate to edit profile
              // This will be handled by the profile screen
            },
          ),
          _buildListTile(
            icon: Icons.lock_outline,
            title: 'Privacy',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.security_outlined,
            title: 'Security',
            onTap: () {
              _showComingSoon();
            },
          ),

          const SizedBox(height: 24),

          // Preferences Section
          _buildSectionHeader('Preferences'),
          _buildListTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.language_outlined,
            title: 'Language',
            subtitle: 'English',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: 'Monochrome',
            onTap: () {
              _showComingSoon();
            },
          ),

          const SizedBox(height: 24),

          // Content Section
          _buildSectionHeader('Content'),
          _buildListTile(
            icon: Icons.bookmark_outline,
            title: 'Saved',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.download_outlined,
            title: 'Downloads',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.storage_outlined,
            title: 'Storage',
            subtitle: 'Clear cache',
            onTap: () {
              _showClearCacheDialog();
            },
          ),

          const SizedBox(height: 24),

          // Support Section
          _buildSectionHeader('Support'),
          _buildListTile(
            icon: Icons.help_outline,
            title: 'Help & FAQ',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.bug_report_outlined,
            title: 'Report a Bug',
            onTap: () {
              _showComingSoon();
            },
          ),

          const SizedBox(height: 24),

          // Legal Section
          _buildSectionHeader('Legal'),
          _buildListTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () {
              _showComingSoon();
            },
          ),
          _buildListTile(
            icon: Icons.gavel_outlined,
            title: 'Licenses',
            onTap: () {
              _showComingSoon();
            },
          ),

          const SizedBox(height: 24),

          // About Section
          _buildSectionHeader('About'),
          _buildListTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: _appVersion.isEmpty ? 'Loading...' : _appVersion,
            onTap: null,
          ),
          _buildListTile(
            icon: Icons.favorite_outline,
            title: 'Rate Mimely',
            onTap: () {
              _showComingSoon();
            },
          ),

          const SizedBox(height: 32),

          // Sign Out Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutlinedButton(
              onPressed: _handleSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Sign Out'),
            ),
          ),

          const SizedBox(height: 32),

          // Footer
          Center(
            child: Text(
              'Made with ❤️ and AI',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        title,
        style: AppTextStyles.h4.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.inputBackground,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium,
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : null,
      trailing: onTap != null
          ? const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            )
          : null,
      onTap: onTap,
    );
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Clear Cache',
          style: AppTextStyles.h3,
        ),
        content: Text(
          'This will clear all cached images and data. Your saved content will not be affected.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showComingSoon();
            },
            child: Text(
              'Clear',
              style: AppTextStyles.button.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
