import 'package:flutter/material.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final faqItems = [
      {
        'question': 'Bagaimana cara memesan tiket penerbangan?',
        'answer':
            '1. Buka aplikasi GoFlight\n2. Pilih menu Penerbangan\n3. Masukkan kota asal dan tujuan\n4. Pilih tanggal keberangkatan\n5. Cari dan pilih penerbangan\n6. Lanjutkan ke pembayaran'
      },
      {
        'question': 'Bagaimana cara membatalkan pemesanan?',
        'answer':
            'Anda dapat membatalkan pemesanan melalui menu "Perjalanan Saya" jika masih ada kursi tersedia dan penerbangan belum terbang. Akan ada biaya pembatalan sesuai kebijakan maskapai.'
      },
      {
        'question': 'Metode pembayaran apa saja yang tersedia?',
        'answer':
            'GoFlight menerima pembayaran melalui:\n• Kartu Kredit (Visa, Mastercard)\n• Transfer Bank (ATM/VA)\n• QRIS\n• E-Wallet\n• TPayLater'
      },
      {
        'question': 'Bagaimana cara menggunakan promo?',
        'answer':
            'Promo otomatis diterapkan saat Anda memilih penerbangan yang memiliki tanda promo. Diskon akan ditampilkan saat checkout.'
      },
      {
        'question': 'Apakah ada fitur e-tiket mobile?',
        'answer':
            'Ya! Anda dapat mengunduh e-tiket digital (boarding pass) dari menu "Perjalanan Saya" setelah pembayaran berhasil.'
      },
      {
        'question': 'Bagaimana cara menghubungi customer service?',
        'answer':
            'Gunakan fitur "Hubungi Customer Service" di menu Dukungan. Tim kami siap membantu Anda 24/7.'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: faqItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = faqItems[index];
          return Card(
            child: ExpansionTile(
              title: Text(
                item['question']!,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    item['answer']!,
                    style: const TextStyle(height: 1.6),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
