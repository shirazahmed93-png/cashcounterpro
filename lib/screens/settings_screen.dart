import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../main.dart';
import '../services/hive_service.dart';
import '../services/ad_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_banner_ad.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isExporting = false;

  void _toggleDarkMode() {
    final currentMode = ref.read(themeProvider);
    final newMode =
        currentMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    ref.read(themeProvider.notifier).state = newMode;
    HiveService().saveSetting('theme_mode', newMode.name);
  }

  void _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to clear all data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await HiveService().clearAllData();
        ref.read(denominationCountsProvider.notifier).state = {
          2000: 0,
          500: 0,
          200: 0,
          100: 0,
          50: 0,
          20: 0,
          10: 0,
          5: 0,
          2: 0,
          1: 0,
        };
        ref.read(totalCashProvider.notifier).state = 0.0;
        _showSuccessSnackBar('All data cleared successfully');
      } catch (e) {
        _showErrorSnackBar('Failed to clear data');
      }
    }
  }

  void _upgradeToProDialog() {
    if (ref.read(premiumProvider)) {
      _showSuccessSnackBar('You are already a premium user!');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.diamond, color: AppConstants.accentGold),
            const SizedBox(width: 8),
            const Text('Upgrade to Pro'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get Cash Counter Pro for just ₹${AppConstants.premiumPrice}!',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const Text('✨ Ad-free experience'),
            const SizedBox(height: 8),
            const Text('📊 Advanced statistics'),
            const SizedBox(height: 8),
            const Text('🔄 Cloud sync & backup'),
            const SizedBox(height: 8),
            const Text('🎯 Priority support'),
            const SizedBox(height: 16),
            Text(
              'One-time purchase, lifetime access!',
              style: TextStyle(
                color: AppConstants.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maybe Later'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _watchRewardedAdForPremium();
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Watch Ad for Free Trial'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.accentGold,
              foregroundColor: AppConstants.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  void _watchRewardedAdForPremium() {
    AdService().showRewardedAd(
      onUserEarnedReward: (RewardItem reward) {
        // Give user 24 hours of premium for free
        ref.read(premiumProvider.notifier).state = true;
        HiveService().setPremiumStatus(true);
        _showSuccessSnackBar(
            '🎉 Premium activated for 24 hours! Enjoy ad-free experience.');

        // Set timer to revert back (in real app, this would be handled server-side)
        Future.delayed(const Duration(hours: 24), () {
          if (mounted) {
            ref.read(premiumProvider.notifier).state = false;
            HiveService().setPremiumStatus(false);
          }
        });
      },
    );
  }

  void _shareApp() {
    Share.share(
      'Check out Cash Counter Pro - the best Indian currency counter app!\n\n'
      'Download now:\n'
      'Android: ${AppConstants.playStoreUrl}\n'
      'iOS: ${AppConstants.appStoreUrl}',
      subject: 'Cash Counter Pro - Indian Currency Counter',
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: Image.asset(
        'assets/images/branding.png',
        width: 64,
        height: 64,
      ),
      children: [
        const SizedBox(height: 16),
        Text(AppConstants.appDescription),
        const SizedBox(height: 16),
        const Text('Developed with ❤️ for efficient cash counting'),
      ],
    );
  }

  void _exportBackup() async {
    setState(() => _isExporting = true);

    try {
      final data = HiveService().exportData();
      if (data.isNotEmpty) {
        // In a real app, you'd save this to a file and share it
        await Share.share(
          'Cash Counter Pro Backup Data\n\nEntries: ${data['cash_entries']?.length ?? 0}\n'
          'Exported: ${data['exported_at']}\n\n'
          'Import this data in Cash Counter Pro to restore your history.',
          subject: 'Cash Counter Pro - Data Backup',
        );
        _showSuccessSnackBar('Backup data shared successfully');
      } else {
        _showErrorSnackBar('No data to backup');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to create backup');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppConstants.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(premiumProvider);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Column(
        children: [
          // Banner Ad (only for non-premium users)
          if (!isPremium) const CustomBannerAd(),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              children: [
                // Premium Status Card
                if (isPremium)
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppConstants.accentGold,
                          AppConstants.lightGold
                        ],
                      ),
                      borderRadius:
                          BorderRadius.circular(AppConstants.borderRadius),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.diamond,
                            color: Colors.white, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Premium User',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Thanks for supporting us!',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().scale(),

                // Settings Sections
                _buildSectionHeader('Preferences'),
                _buildSettingsTile(
                  icon: isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  title: 'Dark Mode',
                  subtitle: 'Toggle dark/light theme',
                  trailing: Switch(
                    value: isDarkMode,
                    onChanged: (_) => _toggleDarkMode(),
                    activeColor: AppConstants.primaryGreen,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                const SizedBox(height: 24),

                _buildSectionHeader('Premium'),
                if (!isPremium)
                  _buildSettingsTile(
                    icon: Icons.diamond,
                    title: 'Upgrade to Pro',
                    subtitle: 'Remove ads & unlock features',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppConstants.accentGold,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '₹${AppConstants.premiumPrice}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    onTap: _upgradeToProDialog,
                  )
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slide(begin: const Offset(-1, 0), end: Offset.zero),

                if (!isPremium)
                  _buildSettingsTile(
                    icon: Icons.play_circle_fill,
                    title: 'Watch Ad for Free Trial',
                    subtitle: 'Get 24h premium access',
                    onTap: _watchRewardedAdForPremium,
                  )
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slide(begin: const Offset(-1, 0), end: Offset.zero),

                const SizedBox(height: 24),

                _buildSectionHeader('Data & Backup'),
                _buildSettingsTile(
                  icon: Icons.backup,
                  title: 'Export Backup',
                  subtitle: 'Save your data externally',
                  trailing: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: _isExporting ? null : _exportBackup,
                )
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                _buildSettingsTile(
                  icon: Icons.delete_forever,
                  title: 'Clear All Data',
                  subtitle: 'Delete all saved entries',
                  iconColor: Colors.red,
                  onTap: _clearAllData,
                )
                    .animate()
                    .fadeIn(delay: 500.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                const SizedBox(height: 24),

                _buildSectionHeader('Support & Info'),
                _buildSettingsTile(
                  icon: Icons.share,
                  title: 'Share App',
                  subtitle: 'Tell your friends about us',
                  onTap: _shareApp,
                )
                    .animate()
                    .fadeIn(delay: 600.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                _buildSettingsTile(
                  icon: Icons.star_rate,
                  title: 'Rate on Play Store',
                  subtitle: 'Help us with a 5-star review',
                  onTap: () {
                    // In real app, open Play Store/App Store
                    _showSuccessSnackBar('Thanks for your support!');
                  },
                )
                    .animate()
                    .fadeIn(delay: 700.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                _buildSettingsTile(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'App version & information',
                  onTap: _showAboutDialog,
                )
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .slide(begin: const Offset(-1, 0), end: Offset.zero),

                const SizedBox(height: 32),

                // App Version
                Center(
                  child: Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ).animate().fadeIn(delay: 900.ms),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    'Made with ❤️ in India',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                  ),
                ).animate().fadeIn(delay: 1000.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppConstants.primaryGreen,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? AppConstants.primaryGreen).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor ?? AppConstants.primaryGreen,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text(subtitle),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
