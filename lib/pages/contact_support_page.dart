import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import 'ai_chat_page.dart';

/// Hubungi Layanan Page persis sesuai DESAIN APPS/Tampilan Icon Flight/10.png
class ContactSupportPage extends StatelessWidget {
  const ContactSupportPage({super.key});

  void _showWhatsAppDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
            SizedBox(width: 10),
            Text('Chat WhatsApp'),
          ],
        ),
        content: const Text(
          'Tim Customer Service Go Flight siap membantu 24/7 melalui WhatsApp resmi:\n\n+62 812-3456-7890\n\nRata-rata waktu respon: < 2 menit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Menghubungkan ke WhatsApp CS Go Flight...'),
                  backgroundColor: Color(0xFF25D366),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(120, 40),
              backgroundColor: const Color(0xFF25D366),
            ),
            child: const Text('Mulai Chat'),
          ),
        ],
      ),
    );
  }

  void _showPhoneDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.call_rounded, color: AppColors.primaryBlue),
            SizedBox(width: 10),
            Text('Call Center 24 Jam'),
          ],
        ),
        content: const Text(
          'Hubungi Call Center resmi PT. Maju Bersama (Go Flight):\n\n☎️ (021) 1234-5678\n☎️ 0804-1-800-888 (Bebas Pulsa)\n\nLayanan darurat reschedule & refund tersedia 24 jam.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Memanggil Call Center (021) 1234-5678...'),
                  backgroundColor: AppColors.primaryBlue,
                ),
              );
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
            child: const Text('Hubungi'),
          ),
        ],
      ),
    );
  }

  void _showEmailSupportSheet(BuildContext context) {
    final appState = AppStateScope.of(context);
    final subjectCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kirim Email Dukungan',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Dari: ${appState.userEmail.isNotEmpty ? appState.userEmail : 'pengguna@goflight.com'} → support@goflight.com',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(
                hintText: 'Subjek bantuan (contoh: Reschedule tiket)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: msgCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Jelaskan kendala atau pertanyaan Anda...',
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                final ticketId =
                    'CS-${DateTime.now().millisecondsSinceEpoch % 100000}';
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Laporan terkirim! Nomor tiket bantuan: $ticketId',
                    ),
                    backgroundColor: AppColors.primaryBlue,
                  ),
                );
              },
              child: const Text('Kirim Pesan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Hubungi Layanan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(30, 42, 30, 24),
        child: Column(
          children: [
            _SupportOptionCard(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'Chat WhatsApp',
              onTap: () => _showWhatsAppDialog(context),
            ),
            const SizedBox(height: 24),
            _SupportOptionCard(
              icon: Icons.phone_in_talk_outlined,
              label: 'Telepon',
              onTap: () => _showPhoneDialog(context),
            ),
            const SizedBox(height: 24),
            _SupportOptionCard(
              icon: Icons.mail_outline_rounded,
              label: 'Email Dukungan',
              onTap: () => _showEmailSupportSheet(context),
            ),
            const SizedBox(height: 24),
            _SupportOptionCard(
              icon: Icons.auto_awesome_rounded,
              iconColor: AppColors.primaryBlue,
              label: 'AI Travel Assistant',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AIChatPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;
  final VoidCallback onTap;

  const _SupportOptionCard({
    required this.icon,
    required this.label,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  icon,
                  size: 30,
                  color: iconColor ?? const Color(0xFF111111),
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
