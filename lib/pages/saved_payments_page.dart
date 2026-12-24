import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/airline_logo.dart';
import 'payment_history_page.dart';

/// Halaman Atur Pembayaran Tersimpan (dibuka dari card Pembayaran di MenuPage)
class SavedPaymentsPage extends StatelessWidget {
  const SavedPaymentsPage({super.key});

  void _showAddCardSheet(BuildContext context) {
    final appState = AppStateScope.of(context);
    final labelCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    String selectedType = 'Visa';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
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
                'Tambah Metode Pembayaran',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: ['Visa', 'Mastercard', 'GoPay', 'OVO'].map((t) {
                  final sel = t == selectedType;
                  return ChoiceChip(
                    label: Text(t),
                    selected: sel,
                    selectedColor: AppColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setSheetState(() => selectedType = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                  hintText: 'Nama Kartu / Akun (cth: Kartu Pribadi)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: numberCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Nomor Kartu / Nomor HP',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  final raw = numberCtrl.text.trim();
                  if (raw.length < 4) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Masukkan minimal 4 digit nomor.'),
                      ),
                    );
                    return;
                  }
                  final last4 = raw.substring(raw.length - 4);
                  appState.addPaymentAccount(
                    PaymentAccount(
                      id: 'pm_${DateTime.now().millisecondsSinceEpoch}',
                      label: labelCtrl.text.trim().isEmpty
                          ? '$selectedType Saya'
                          : labelCtrl.text.trim(),
                      maskedNumber: '•••• •••• •••• $last4',
                      type: selectedType,
                    ),
                  );
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Metode pembayaran berhasil disimpan!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('Simpan Metode Pembayaran'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: const Text('Pembayaran Tersimpan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Kartu & E-Wallet Tersimpan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          for (final acc in appState.paymentAccounts)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppShadows.soft,
              ),
              child: Row(
                children: [
                  if (acc.type == 'Visa')
                    const VisaBadge()
                  else if (acc.type == 'Mastercard')
                    const MastercardBadge()
                  else
                    Container(
                      width: 68,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          acc.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          acc.maskedNumber,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorRed,
                    ),
                    onPressed: () => appState.removePaymentAccount(acc.id),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => _showAddCardSheet(context),
            icon: const Icon(Icons.add_card_rounded),
            label: const Text('Tambah Kartu / E-Wallet'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaymentHistoryPage()),
              );
            },
            icon: const Icon(Icons.history_rounded),
            label: const Text('Lihat Riwayat Pembayaran'),
          ),
        ],
      ),
    );
  }
}
