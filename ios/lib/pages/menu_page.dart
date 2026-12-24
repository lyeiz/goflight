import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import 'settings_page.dart';
import 'profile_page.dart';
import 'tpay_later_page.dart';
import 'payment_methods_page.dart';
import 'payment_history_page.dart';
import 'contact_support_page.dart';
import 'help_center_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Akun & Pembayaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: CircleAvatar(
                child: appState.profilePhotoAsset != null
                    ? ClipOval(
                        child: Image.asset(
                          appState.profilePhotoAsset!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.person),
              ),
              title: Text(appState.userName),
              subtitle: Text(
                'Masuk dengan ${appState.userEmail}',
              ),
              trailing: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
                child: const Text('Lihat Profil'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'TPayLater',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('TPayLater'),
              subtitle: const Text('Ada promo spesial untuk pengguna baru'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TPayLaterPage()),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Pembayaran'),
              subtitle: const Text(
                'Atur semua pembayaran yang disimpan',
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaymentMethodsPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat Pembayaran'),
              subtitle: const Text(
                'Lihat semua transaksi pemesanan Anda',
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaymentHistoryPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Dukungan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Hubungi Customer Service'),
              subtitle: const Text('Chat dengan tim support kami'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ContactSupportPage(),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Pusat Bantuan'),
              subtitle: const Text('FAQ dan panduan penggunaan'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HelpCenterPage()),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Tentang Aplikasi'),
              subtitle: const Text('Versi 1.0.0'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go Flight v1.0.0 - Build 001'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
