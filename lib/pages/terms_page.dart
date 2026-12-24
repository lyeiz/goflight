import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyleTitle =
        const TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    return Scaffold(
      appBar: AppBar(title: const Text('Syarat & Ketentuan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dengan menggunakan aplikasi GoFlight yang dikembangkan oleh '
              'PT. Maju Bersama, kamu dianggap telah membaca, memahami, dan '
              'menyetujui Syarat & Ketentuan berikut:',
            ),
            const SizedBox(height: 16),
            Text('1. Penggunaan Akun', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Pengguna bertanggung jawab atas kerahasiaan akun dan password.\n'
              '  Aktivitas yang terjadi di dalam akun menjadi tanggung jawab pengguna.\n'
              '  PT. Maju Bersama tidak bertanggung jawab atas penyalahgunaan akun akibat kelalaian pengguna.',
            ),
            const SizedBox(height: 12),
            Text('2. Pemesanan & Pembayaran', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Data penerbangan yang ditampilkan bersifat simulasi untuk keperluan tugas kuliah / demo.\n'
              '  Bukti pembayaran & barcode yang tampil di dalam aplikasi hanya contoh (dummy).\n'
              '  Tidak ada transaksi finansial nyata yang diproses oleh aplikasi ini.',
            ),
            const SizedBox(height: 12),
            Text('3. TPayLater', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Fitur TPayLater di aplikasi ini adalah simulasi milik PT. Maju Bersama.\n'
              '  Proses verifikasi KTP, selfie, dan CS hanya digambarkan sebagai alur logika sistem.\n'
              '  Limit dan tagihan yang muncul bukan merupakan hutang nyata.',
            ),
            const SizedBox(height: 12),
            Text('4. Data Pribadi', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Nama dan email yang dimasukkan hanya disimpan secara lokal selama aplikasi berjalan.\n'
              '  Versi ini tidak mengirimkan data ke server mana pun.\n'
              '  Untuk produksi, PT. Maju Bersama dapat menambahkan kebijakan privasi terpisah.',
            ),
            const SizedBox(height: 12),
            Text('5. Perubahan Ketentuan', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '• PT. Maju Bersama berhak mengubah Syarat & Ketentuan kapan saja untuk keperluan pengembangan lanjutan.',
            ),
            const SizedBox(height: 24),
            const Text(
              'Catatan: Dokumen ini dibuat untuk mendukung tugas kuliah dan '
              'dapat dijadikan lampiran laporan.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
