import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import 'login_page.dart';

class PrivacySecurityPage extends StatelessWidget {
  const PrivacySecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: const Text('Privat Profil & Keamanan'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            activeTrackColor: AppColors.primaryBlue,
            title: const Text('Bagikan Profil'),
            subtitle: const Text('Izinkan orang lain melihat profil Anda'),
            value: appState.shareProfile,
            onChanged: (v) => appState.setPrivacyOptions(share: v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            activeTrackColor: AppColors.primaryBlue,
            title: const Text('Profil Publik'),
            subtitle: const Text('Buat profil Anda dapat dilihat publik'),
            value: appState.publicProfile,
            onChanged: (v) => appState.setPrivacyOptions(publicProf: v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            activeTrackColor: AppColors.primaryBlue,
            title: const Text('Data Analytics'),
            subtitle: const Text('Bantu kami meningkatkan performa aplikasi'),
            value: appState.allowDataAnalytics,
            onChanged: (v) => appState.setPrivacyOptions(analytics: v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            activeTrackColor: AppColors.primaryBlue,
            title: const Text('Verifikasi Dua Faktor (2FA)'),
            subtitle: const Text('Perlindungan ekstra saat login'),
            value: appState.twoFactorEnabled,
            onChanged: (v) {
              appState.setPrivacyOptions(twoFactor: v);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    v
                        ? 'Verifikasi dua faktor diaktifkan'
                        : 'Verifikasi dua faktor dimatikan',
                  ),
                  backgroundColor: AppColors.primaryBlue,
                ),
              );
            },
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Pribadi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorRed,
                    ),
                    title: const Text(
                      'Hapus Akun',
                      style: TextStyle(
                        color: AppColors.errorRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text(
                      'Hapus akun dan keluar dari aplikasi',
                    ),
                    onTap: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          title: const Text(
                            'Hapus Akun?',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          content: const Text(
                            'Tindakan ini tidak dapat dibatalkan. Akun Anda akan dihapus dari perangkat ini.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Batal'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.errorRed,
                                minimumSize: const Size(100, 40),
                              ),
                              onPressed: () {
                                appState.deleteCurrentAccount();
                                Navigator.of(ctx).pop();
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginPage(),
                                  ),
                                  (_) => false,
                                );
                              },
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
