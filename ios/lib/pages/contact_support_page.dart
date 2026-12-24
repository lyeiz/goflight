import 'package:flutter/material.dart';
import 'ai_chat_page.dart';
import 'contact_support_form_page.dart';

class _ChatMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
  });
}

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _messages = [
    _ChatMessage(
      text: 'Selamat datang di Go Flight Customer Service',
      isBot: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    _ChatMessage(
      text: 'Ada yang bisa kami bantu?',
      isBot: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
  ];
  final _controller = TextEditingController();
  late ScrollController _scrollController;

  // Quick reply options
  final List<String> _quickReplies = [
    'Akun saya sedang bermasalah',
    'Pengajuan refund',
    'Masalah pembayaran',
    'Perubahan jadwal penerbangan',
    'Pembatalan tiket',
    'Status pemesanan',
    'Masalah dengan booking',
    'Pertanyaan lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(
        text: _controller.text,
        isBot: false,
        timestamp: DateTime.now(),
      ));

      // Simulate bot response after 1 second
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            _messages.add(_ChatMessage(
              text: _getBotResponse(_controller.text),
              isBot: true,
              timestamp: DateTime.now(),
            ));
          });
          _scrollToBottom();
        }
      });
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getBotResponse(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('akun') || lower.contains('account')) {
      return 'Kami memahami ada masalah dengan akun Anda. Bisakah Anda menjelaskan lebih detail? Apakah Anda tidak bisa login, atau ada masalah lain?';
    } else if (lower.contains('refund') || lower.contains('uang kembali')) {
      return 'Untuk pengajuan refund, silakan masukkan nomor booking Anda. Kami akan memproses refund dalam 5-7 hari kerja setelah persetujuan.';
    } else if (lower.contains('pembayaran') || lower.contains('payment')) {
      return 'Ada masalah dengan pembayaran? Cek apakah koneksi internet stabil saat melakukan pembayaran. Jika masalah berlanjut, coba gunakan metode pembayaran lain.';
    } else if (lower.contains('jadwal') || lower.contains('ubah')) {
      return 'Untuk mengubah jadwal, hubungi customer service kami. Anda bisa mengubah jadwal hingga 24 jam sebelum keberangkatan dengan biaya perubahan sesuai kebijakan kami.';
    } else if (lower.contains('batal') || lower.contains('cancel')) {
      return 'Untuk membatalkan tiket, silakan ke menu "My Trips" dan pilih flight yang ingin dibatalkan. Pembatalan dapat dilakukan hingga 24 jam sebelum keberangkatan.';
    } else if (lower.contains('status') || lower.contains('pesanan')) {
      return 'Cek status pemesanan Anda di menu "My Trips". Anda bisa melihat detail flight, status pembayaran, dan status keberangkatan.';
    } else if (lower.contains('booking')) {
      return 'Ada masalah saat booking? Pastikan semua data penumpang sudah lengkap dan benar. Jika masalah berlanjut, coba refresh halaman atau gunakan browser lain.';
    } else {
      return 'Terima kasih atas pertanyaannya. Tim customer service kami akan membantu Anda sesegera mungkin. Bisakah Anda menjelaskan masalah Anda lebih detail?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Chat Support'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          // Support Options Bar
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Tooltip(
                    message: 'AI Assistant',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AIChatPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('🤖 AI'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Contact Form',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const ContactSupportFormPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.mail),
                      label: const Text('📝 Form'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Direct Contact',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('📞 Hubungi kami di +62 21 1234 5678'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('☎️ Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Align(
                    alignment: msg.isBot
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: msg.isBot
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isBot
                                ? Colors.grey[200]
                                : Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            msg.text,
                            style: TextStyle(
                              color: msg.isBot ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                          style:
                              const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Quick reply buttons
          if (_messages.length <= 2)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: _quickReplies.map((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ElevatedButton(
                      onPressed: () {
                        _controller.text = reply;
                        _sendMessage();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.1),
                        foregroundColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(reply),
                    ),
                  );
                }).toList(),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
