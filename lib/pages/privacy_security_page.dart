import 'package:flutter/material.dart';

class PrivacySecurityPage extends StatefulWidget {
  const PrivacySecurityPage({super.key});
  @override
  State<PrivacySecurityPage> createState() => _PrivacySecurityPageState();
}

class _PrivacySecurityPageState extends State<PrivacySecurityPage> {
  bool _shareProfile = false;
  bool _publicProfile = false;
  bool _allowDataAnalytics = true;
  bool _twoFactorEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Keamanan')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Bagikan Profil'),
            subtitle: const Text('Izinkan orang lain melihat profil Anda'),
            trailing: Switch(
              value: _shareProfile,
              onChanged: (v) => setState(() => _shareProfile = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Profil Publik'),
            subtitle: const Text('Buat profil Anda dapat dilihat publik'),
            trailing: Switch(
              value: _publicProfile,
              onChanged: (v) => setState(() => _publicProfile = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Data Analytics'),
            subtitle: const Text('Bantu kami memperbaiki layanan'),
            trailing: Switch(
              value: _allowDataAnalytics,
              onChanged: (v) => setState(() => _allowDataAnalytics = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Verifikasi Dua Faktor'),
            subtitle: const Text('Tingkatkan keamanan akun Anda'),
            trailing: Switch(
              value: _twoFactorEnabled,
              onChanged: (v) {
                setState(() => _twoFactorEnabled = v);
                if (v) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Verifikasi dua faktor diaktifkan'),
                    ),
                  );
                }
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'Data Pribadi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Hapus Akun'),
                  subtitle: const Text('Hapus semua data pribadi Anda'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Hapus Akun?'),
                        content: const Text(
                          'Tindakan ini tidak dapat dibatalkan. Semua data Anda akan dihapus permanen.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Akun dihapus'),
                                ),
                              );
                            },
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
