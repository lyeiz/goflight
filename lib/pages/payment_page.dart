import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/airline_logo.dart';
import 'payment_success_page.dart';

/// Pembayaran Page persis sesuai DESAIN APPS/Tampilan Icon Flight/14.png & PDF page 25
/// + Dukungan metode Traveloka lengkap (Visa, Mastercard, TPayLater, QRIS, VA, E-Wallet)
class PaymentPage extends StatefulWidget {
  final Flight flight;
  final String passengerName;
  final String phone;
  final int passengers;
  final CabinClass cabinClass;
  final double totalPrice;
  final String seatNumber;
  final bool hasExtraBaggage;
  final bool hasInsurance;
  final String? promoCode;
  final double discountAmount;

  const PaymentPage({
    super.key,
    required this.flight,
    required this.passengerName,
    required this.phone,
    required this.passengers,
    required this.cabinClass,
    required this.totalPrice,
    this.seatNumber = '12A',
    this.hasExtraBaggage = false,
    this.hasInsurance = false,
    this.promoCode,
    this.discountAmount = 0,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  PaymentMethod _selectedMethod = PaymentMethod.visa;
  final _cardNumberCtrl = TextEditingController(text: '4242 •••• •••• 4242');
  bool _isProcessing = false;

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _handlePay() async {
    final appState = AppStateScope.of(context);
    final viaPayLater = _selectedMethod == PaymentMethod.payLater;

    if (viaPayLater && appState.payLater.available < widget.totalPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Limit TPayLater tidak mencukupi. Pilih metode pembayaran lain atau lunasi tagihan aktif.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 650));

    if (!mounted) return;

    final booking = appState.createBooking(
      flight: widget.flight,
      name: widget.passengerName,
      phone: widget.phone,
      passengers: widget.passengers,
      cabinClass: widget.cabinClass,
      method: _selectedMethod,
      viaPayLater: viaPayLater,
      finalTotalPrice: widget.totalPrice,
      seatNumber: widget.seatNumber,
      hasExtraBaggage: widget.hasExtraBaggage,
      hasInsurance: widget.hasInsurance,
      promoCode: widget.promoCode,
      discountAmount: widget.discountAmount,
    );

    setState(() => _isProcessing = false);

    if (booking == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memproses pemesanan. Silakan coba lagi.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PaymentSuccessPage(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final f = widget.flight;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ringkasan Penerbangan (persis Figma 14.png)
                  Text(
                    'Ringkasan Penerbangan',
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Berangkat ${formatTimeDot(f.departure)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              f.from,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              f.fromCountry,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 32,
                          color: AppColors.textDark,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Tiba ${formatTimeDot(f.arrival)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              f.to,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              f.toCountry,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Metode Pembayaran (persis Figma 14.png: Visa, Mastercard + Traveloka extras)
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Visa
                  _PaymentMethodTile(
                    leading: const VisaBadge(),
                    title: 'Visa',
                    selected: _selectedMethod == PaymentMethod.visa,
                    onTap: () =>
                        setState(() => _selectedMethod = PaymentMethod.visa),
                  ),
                  const SizedBox(height: 14),

                  // Mastercard
                  _PaymentMethodTile(
                    leading: const MastercardBadge(),
                    title: 'Mastercard',
                    selected: _selectedMethod == PaymentMethod.masterCard,
                    onTap: () => setState(
                      () => _selectedMethod = PaymentMethod.masterCard,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // TPayLater
                  _PaymentMethodTile(
                    leading: Container(
                      width: 68,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: AppColors.primaryBlue,
                        size: 26,
                      ),
                    ),
                    title: 'TPayLater',
                    subtitle:
                        'Limit tersedia: ${formatCurrency(appState.payLater.available, currency: appState.currency)}',
                    selected: _selectedMethod == PaymentMethod.payLater,
                    onTap: () => setState(
                      () => _selectedMethod = PaymentMethod.payLater,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // QRIS
                  _PaymentMethodTile(
                    leading: Container(
                      width: 68,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        color: AppColors.textDark,
                        size: 28,
                      ),
                    ),
                    title: 'QRIS',
                    subtitle: 'Bayar instan via scan QR semua bank & e-wallet',
                    selected: _selectedMethod == PaymentMethod.qris,
                    onTap: () =>
                        setState(() => _selectedMethod = PaymentMethod.qris),
                  ),
                  const SizedBox(height: 14),

                  // Virtual Account / Transfer Bank
                  _PaymentMethodTile(
                    leading: Container(
                      width: 68,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.primaryBlue,
                        size: 26,
                      ),
                    ),
                    title: 'Transfer Bank / Virtual Account',
                    subtitle: 'BCA, Mandiri, BNI, BRI',
                    selected: _selectedMethod == PaymentMethod.atm,
                    onTap: () =>
                        setState(() => _selectedMethod = PaymentMethod.atm),
                  ),
                  const SizedBox(height: 24),

                  // Card Number Row (persis Figma 14.png ketika Visa/Mastercard dipilih)
                  if (_selectedMethod == PaymentMethod.visa ||
                      _selectedMethod == PaymentMethod.masterCard) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cardNumberCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Card Number',
                              labelStyle: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                              border: const UnderlineInputBorder(),
                              enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              filled: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          _selectedMethod == PaymentMethod.visa
                              ? 'VISA'
                              : 'MC',
                          style: const TextStyle(
                            color: AppColors.ctaBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Total + Bayar CTA (persis Figma 14.png)
          Container(
            padding: EdgeInsets.fromLTRB(
              24,
              14,
              24,
              MediaQuery.of(context).padding.bottom + 18,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      formatCurrency(
                        widget.totalPrice,
                        currency: appState.currency,
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handlePay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ctaBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Bayar',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.leading,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Circle Checkmark Indicator (persis Figma 14.png)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.ctaBlue : Colors.white,
                boxShadow: AppShadows.soft,
                border: selected
                    ? null
                    : Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 17)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
