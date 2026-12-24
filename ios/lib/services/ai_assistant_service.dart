import 'package:flutter/foundation.dart';

class AIMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? category;

  AIMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.category,
  });
}

class AIAssistantService extends ChangeNotifier {
  static final AIAssistantService _instance = AIAssistantService._internal();

  List<AIMessage> messages = [];
  bool isLoading = false;

  factory AIAssistantService() {
    return _instance;
  }

  AIAssistantService._internal() {
    _initializeGreeting();
  }

  void _initializeGreeting() {
    messages = [
      AIMessage(
        id: 'greeting_1',
        text: 'Halo! [wave] Saya adalah AI Assistant Go Flight',
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      AIMessage(
        id: 'greeting_2',
        text:
            'Saya siap membantu Anda dengan pertanyaan tentang penerbangan, pemesanan, pembayaran, dan berbagai masalah lainnya. Tanya apa saja! [airplane]',
        isUser: false,
        timestamp:
            DateTime.now().subtract(const Duration(minutes: 1, seconds: 30)),
      ),
    ];
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMsg = AIMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    messages.add(userMsg);
    notifyListeners();

    // Simulate AI thinking
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    // Generate AI response
    final response = _generateAIResponse(text);

    isLoading = false;

    messages.add(response);
    notifyListeners();
  }

  AIMessage _generateAIResponse(String userMessage) {
    final lower = userMessage.toLowerCase().trim();
    String response = '';
    String? category;

    // Flight search keywords
    if (_contains(
        lower, ['cari', 'flight', 'jadwal', 'keberangkatan', 'terbang'])) {
      category = 'Penerbangan';
      if (_contains(lower, ['murah', 'harga', 'diskon', 'promo'])) {
        response =
            'Untuk mencari penerbangan termurah, saya sarankan:\n1. Cari di menu "Search Flight"\n2. Gunakan filter "Lowest Price"\n3. Pilih waktu keberangkatan yang fleksibel\n4. Cek promo spesial\n5. Terbang di hari kerja lebih murah\n\nAda promo hingga 40%! Mau saya bantu?';
      } else {
        response =
            'Untuk mencari penerbangan, ikuti langkah ini:\n1. Buka menu Search Flight\n2. Pilih bandara asal dan tujuan\n3. Tentukan tanggal\n4. Pilih kelas penerbangan\n5. Klik Cari Penerbangan\n6. Pilih flight yang Anda inginkan\n\nAda pertanyaan spesifik?';
      }
    } else if (_contains(lower, ['pesan', 'booking', 'reservasi'])) {
      category = 'Pemesanan';
      if (_contains(lower, ['tidak bisa', 'error', 'gagal'])) {
        response =
            'Ada masalah saat booking? Mari selesaikan:\n1. Pastikan internet stabil\n2. Refresh halaman dan coba lagi\n3. Pastikan data penumpang lengkap\n4. Coba gunakan browser lain\n5. Periksa saldo payment method\n\nMasih gagal? Hubungi customer service!';
      } else {
        response =
            'Proses pemesanan Go Flight:\n1. Pilih penerbangan\n2. Isi data penumpang\n3. Pilih tempat duduk (opsional)\n4. Pilih asuransi (opsional)\n5. Tinjau harga\n6. Pilih metode pembayaran\n7. Selesaikan pembayaran\n\nPertanyaan tentang step tertentu?';
      }
    } else if (_contains(lower,
        ['bayar', 'pembayaran', 'payment', 'kartu', 'transfer', 'wallet'])) {
      category = 'Pembayaran';
      if (_contains(lower, ['metode', 'cara'])) {
        response =
            'Metode pembayaran Go Flight:\n1. Kartu Kredit (Visa, Mastercard)\n2. Transfer Bank\n3. E-wallet (GCash, Grab Pay, Alipay)\n4. Buy Now Pay Later\n5. Debit Online\n\nPilih metode yang nyaman!';
      } else if (_contains(lower, ['gagal', 'ditolak', 'error'])) {
        response =
            'Pembayaran ditolak? Coba cara ini:\n1. Kartu Kredit: cek saldo dan hubungi bank\n2. Transfer: pastikan saldo cukup\n3. E-wallet: pastikan saldo dan koneksi internet\n4. Coba metode pembayaran lain\n\nMasih gagal? Hubungi customer service!';
      }
    } else if (_contains(
        lower, ['batal', 'cancel', 'refund', 'uang kembali'])) {
      category = 'Pembatalan';
      response =
          'Kebijakan pembatalan Go Flight:\n1. Buka My Trips\n2. Pilih penerbangan\n3. Klik Batalkan Pesanan\n4. Pilih alasan\n5. Konfirmasi\n\nRefund: hingga 24 jam sebelum terbang = 100%\n12-24 jam = 75%\n6-12 jam = 50%\nLess than 6 jam = 0%';
    } else if (_contains(lower, ['tiket', 'e-ticket', 'boarding'])) {
      category = 'E-Ticket';
      if (_contains(lower, ['mana', 'dimana', 'cek'])) {
        response =
            'Cara dapat E-ticket:\n1. Via Email: dikirim otomatis setelah bayar\n2. Via Aplikasi: My Trips > View E-Ticket\n3. Via Website: Login > My Bookings > Download\n\nE-ticket berlaku selamanya!';
      }
    } else if (_contains(lower, ['bagasi', 'koper', 'luggage'])) {
      category = 'Bagasi';
      response =
          'Bagasi Go Flight:\nEconomy: 20 kg\nPremium: 30 kg\nBusiness: 40 kg\n\nTambah: per 10 kg = Rp 150.000\n\nLarangan: benda berbahaya, obat-obatan';
    } else if (_contains(lower, ['status', 'dimana', 'delay', 'terbang'])) {
      category = 'Status';
      response =
          'Cek status penerbangan:\n1. Aplikasi: My Trips > pilih flight\n2. Website: Track Flight\n3. Bandara: lihat papan informasi\n\nStatus: ON TIME, DELAYED, BOARDING, DEPARTED, IN AIR, LANDED';
    } else if (_contains(lower, ['akun', 'profil', 'login', 'password'])) {
      category = 'Akun';
      if (_contains(lower, ['lupa', 'reset'])) {
        response =
            'Lupa password? Cara reset:\n1. Buka halaman Login\n2. Klik Lupa Password\n3. Masukkan email\n4. Cek email untuk link reset\n5. Buat password baru\n\nPassword kuat: 8+ karakter, huruf besar/kecil, angka, simbol';
      }
    } else if (_contains(lower, ['promo', 'diskon', 'kode', 'voucher'])) {
      category = 'Promo';
      response =
          'Promo Go Flight:\nDiskon hingga 40% untuk rute populer\nBuy 1 Get 1 untuk grup\nMember rewards setiap booking\n\nKode: FLIGHT40, NEWUSER, WEEKEND\n\nGunakan saat pembayaran!';
    } else if (_contains(lower, ['asuransi', 'insurance', 'proteksi'])) {
      category = 'Asuransi';
      response =
          'Asuransi Perjalanan Go Flight:\n1. Travel Protection (Rp 50.000): delay, bagasi hilang\n2. Medical (Rp 75.000): medis darurat\n3. Comprehensive (Rp 125.000): semua\n\nDapat ditambah saat booking!';
    } else if (_contains(
        lower, ['aplikasi', 'bug', 'error', 'crash', 'loading'])) {
      category = 'Teknis';
      response =
          'Masalah teknis? Coba:\n1. Aplikasi lemot: clear cache\n2. Tidak login: periksa email/password, clear cache\n3. Tidak loading: cek koneksi internet\n4. Uninstall & install ulang\n\nMasih error? Hubungi technical support!';
    } else {
      response =
          'Terima kasih atas pertanyaannya!\n\nSaya bisa membantu:\n- Penerbangan & Jadwal\n- Pemesanan\n- Pembayaran\n- Pembatalan & Refund\n- E-Ticket\n- Bagasi\n- Status Penerbangan\n- Akun & Profil\n- Promo\n- Asuransi\n- Teknis\n\nTanya dengan lebih spesifik!';
    }

    return AIMessage(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      text: response,
      isUser: false,
      timestamp: DateTime.now(),
      category: category,
    );
  }

  bool _contains(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  void clearHistory() {
    messages.clear();
    _initializeGreeting();
    notifyListeners();
  }
}
