import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Kami')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'GoFlight',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'PT. Maju Bersama',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Tentang Aplikasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'GoFlight adalah aplikasi pemesanan tiket penerbangan yang memudahkan Anda untuk mencari, membandingkan, dan memesan tiket pesawat dengan harga terbaik. Kami berkomitmen untuk memberikan pengalaman terbaik dalam setiap transaksi.',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 24),
            const Text(
              'Misi Kami',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Menyediakan layanan pemesanan tiket penerbangan yang mudah, aman, dan terpercaya dengan harga yang kompetitif untuk semua masyarakat Indonesia.',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 24),
            const Text(
              'Visi Kami',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Menjadi aplikasi pemesanan tiket penerbangan nomor satu di Indonesia dengan memberikan nilai terbaik kepada pelanggan.',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 24),
            const Text(
              'Kontak',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Email: support@goflight.com\nTelepon: +62 1234 5678\nWebsite: www.goflight.com',
              style: TextStyle(height: 1.8),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
