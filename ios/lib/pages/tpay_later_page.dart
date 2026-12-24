import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import 'contact_support_page.dart';

class TPayLaterPage extends StatelessWidget {
  const TPayLaterPage({super.key});

  String _formatCurrency(double value) {
    final intVal = value.round();
    final s = intVal.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      buf.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return 'Rp ${buf.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final acc = appState.payLater;

    return Scaffold(
      appBar: AppBar(title: const Text('TPayLater')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bayar tiket pesawat nanti\nlebih fleksibel bersama PT. Maju Bersama.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Limit Kamu',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Limit tersedia'),
                      Text(_formatCurrency(acc.available)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Limit'),
                      Text(_formatCurrency(acc.limit)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: acc.used / acc.limit,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => const _TPayLaterIncreaseSheet(),
                      );
                    },
                    icon: const Icon(Icons.support_agent),
                    label: const Text(
                        'Ajukan kenaikan limit via CS PT. Maju Bersama'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Tagihan Aktif'),
              subtitle: Text(_formatCurrency(acc.used)),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('Bayar Sekarang'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat Transaksi Tiket',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (appState.payLaterBookings.isEmpty)
            const Text('Belum ada transaksi dengan TPayLater.'),
          for (final b in appState.payLaterBookings)
            ListTile(
              leading: const Icon(Icons.flight),
              title: Text(b.flight.airline),
              subtitle: Text('${b.flight.from}-${b.flight.to}'),
              trailing: Text(_formatCurrency(b.totalPrice)),
            ),
        ],
      ),
    );
  }
}

class _FakeBarcode extends StatelessWidget {
  final String data;
  const _FakeBarcode({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Text(
            data,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 50,
            color: Colors.grey[300],
            child: const Center(
              child: Icon(Icons.qr_code_2, size: 40, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

class _TPayLaterIncreaseSheet extends StatelessWidget {
  const _TPayLaterIncreaseSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajukan Kenaikan Limit TPayLater',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text(
              'Untuk menaikkan limit TPayLater PT. Maju Bersama, kamu perlu:\n'
              '1. Hubungi CS (chat / telepon)\n'
              '2. Lengkapi verifikasi KTP & selfie\n'
              '3. Tunggu proses review maksimal 1x24 jam.\n\n'
              'Di aplikasi produksi, proses ini akan terhubung ke sistem verifikasi resmi.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ContactSupportPage(),
                      ),
                    );
                  },
                  child: const Text('Hubungi CS Sekarang'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // tutup bottom sheet
                    Future.microtask(() {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Bukti Pengajuan ke CS'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Pengajuan kenaikan limit kamu sudah tercatat oleh CS PT. Maju Bersama.\n'
                                'Simpan barcode ini sebagai bukti.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              _FakeBarcode(
                                data:
                                    'CS-${DateTime.now().millisecondsSinceEpoch % 100000}',
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tunjukkan barcode ini ke CS jika diminta.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    });
                  },
                  child: const Text('Sudah Mengajukan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
