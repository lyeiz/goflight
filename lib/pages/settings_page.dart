import 'package:flutter/material.dart';
import '../database/constants.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import 'about_us_page.dart';
import 'change_password_page.dart';
import 'login_page.dart';
import 'privacy_security_page.dart';
import 'profile_edit_page.dart';
import 'terms_page.dart';

/// Pengaturan Page persis sesuai DESAIN APPS/Tampilan Icon Garis 3 (di bawah)/6.png
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showCurrencyPicker(BuildContext context) {
    final appState = AppStateScope.of(context);
    const currencies = [
      'Rupiah Indonesia',
      'US Dollar (USD)',
      'Singapore Dollar (SGD)',
      'Japanese Yen (JPY)',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pilih Mata Uang',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            for (final c in currencies)
              ListTile(
                title: Text(c),
                trailing: appState.currency == c
                    ? const Icon(Icons.check_circle, color: AppColors.primaryBlue)
                    : null,
                onTap: () {
                  appState.setCurrency(c);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final appState = AppStateScope.of(context);
    const languages = ['Indonesia', 'English'];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pilih Bahasa',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            for (final lang in languages)
              ListTile(
                title: Text(lang),
                trailing: appState.language == lang
                    ? const Icon(Icons.check_circle, color: AppColors.primaryBlue)
                    : null,
                onTap: () {
                  appState.setLanguage(lang);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    final appState = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: appState,
        builder: (_, __) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengaturan Notifikasi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primaryBlue,
                  title: const Text('Notifikasi Aplikasi'),
                  subtitle: const Text('Aktifkan seluruh pemberitahuan Go Flight'),
                  value: appState.notificationEnabled,
                  onChanged: appState.toggleNotification,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primaryBlue,
                  title: const Text('Pengingat Status Penerbangan'),
                  subtitle: const Text('Peringatan boarding, delay, & perubahan gate'),
                  value: appState.flightAlertEnabled,
                  onChanged: appState.toggleFlightAlert,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primaryBlue,
                  title: const Text('Promo & Travel Sale'),
                  subtitle: const Text('Info diskon tiket & voucher terbaru'),
                  value: appState.promoNotificationEnabled,
                  onChanged: appState.togglePromoNotification,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final appState = AppStateScope.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Anda perlu login kembali untuk mengakses pesanan dan TPayLater Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.logout();
              Navigator.of(ctx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              minimumSize: const Size(100, 40),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.sectionGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        children: [
          // Section 1: Akun & Keamanan (persis Figma 6.png)
          const _SectionHeader('Akun & Keamanan'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Informasi Akun',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProfileEditPage(),
                      ),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.verified_user_outlined,
                  title: 'Password & Keamanan',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordPage(),
                      ),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Privat Profil',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacySecurityPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Section 2: Preferensi (Mata Uang & Bahasa, persis Figma 6.png)
          const _SectionHeader('Preferensi'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SettingsValueTile(
                  title: 'Mata Uang',
                  value: appState.currency,
                  onTap: () => _showCurrencyPicker(context),
                ),
                _SettingsValueTile(
                  title: 'Bahasa',
                  value: appState.language,
                  onTap: () => _showLanguagePicker(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Pengaturan Notifikasi (persis Figma 6.png)
          Container(
            color: Colors.white,
            child: _SettingsTile(
              icon: Icons.phonelink_ring_outlined,
              title: 'Pengaturan Notifikasi',
              titleStyle: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
              onTap: () => _showNotificationSettings(context),
            ),
          ),

          const SizedBox(height: 20),

          // Section 4: Versi App, Syarat ketentuan, Tentang Kita (persis Figma 6.png)
          Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Versi App',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        APP_VERSION,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                _SettingsTextTile(
                  title: 'Syarat ketentuan',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TermsPage()),
                    );
                  },
                ),
                _SettingsTextTile(
                  title: 'Tentang Kita',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AboutUsPage()),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 54),

          // Bottom Section: Keluar (persis Figma 6.png)
          Container(
            color: Colors.white,
            child: _SettingsTile(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              titleStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              onTap: () => _confirmLogout(context),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final TextStyle? titleStyle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.titleStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF111111)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: titleStyle ??
                    const TextStyle(
                      fontSize: 17,
                      color: AppColors.textDark,
                    ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primaryBlue,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsValueTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SettingsValueTile({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primaryBlue,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTextTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SettingsTextTile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primaryBlue,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
