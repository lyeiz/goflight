import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/airline_logo.dart';
import 'payment_page.dart';

/// Pesan Tiket Page persis sesuai DESAIN APPS/Tampilan Icon Flight/13.png & PDF page 24
/// + Fitur Traveloka: Pilih Kursi, Bagasi Tambahan, Asuransi, & Kode Promo!
class BookingFormPage extends StatefulWidget {
  final Flight flight;
  final int passengers;
  final CabinClass cabinClass;

  const BookingFormPage({
    super.key,
    required this.flight,
    this.passengers = 1,
    this.cabinClass = CabinClass.economy,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();
  bool _initialized = false;

  String _selectedSeat = '12A';
  bool _extraBaggage = false;
  bool _travelInsurance = false;

  static const double _extraBaggageCost = 150000;
  static const double _insuranceCost = 50000;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _nameCtrl.text =
          appState.userName.isNotEmpty ? appState.userName : 'Lyrrad';
      _phoneCtrl.text =
          appState.userPhone.isNotEmpty ? appState.userPhone : '0821-0000-0000';
      if (appState.appliedPromoCode != null) {
        _promoCtrl.text = appState.appliedPromoCode!;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSeatPicker() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SeatPickerSheet(initialSeat: _selectedSeat),
    );
    if (picked != null) {
      setState(() => _selectedSeat = picked);
    }
  }

  void _applyPromo(BuildContext context) {
    final appState = AppStateScope.of(context);
    final code = _promoCtrl.text.trim();
    if (code.isEmpty) {
      appState.clearPromoCode();
      return;
    }
    final ok = appState.applyPromoCodeString(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Promo ${code.toUpperCase()} berhasil diterapkan!'
              : 'Kode promo tidak ditemukan. Coba: TRAVELSALE50 atau GOFLIGHTNEW',
        ),
        backgroundColor: ok ? AppColors.primaryBlue : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final f = widget.flight;

    final baseTicketTotal =
        f.getPriceForClass(widget.cabinClass) * widget.passengers;
    final addonsTotal = (_extraBaggage ? _extraBaggageCost * widget.passengers : 0) +
        (_travelInsurance ? _insuranceCost * widget.passengers : 0);
    final subtotal = baseTicketTotal + addonsTotal;
    final discount = appState.calculatePromoDiscount(subtotal);
    final finalTotal = (subtotal - discount).clamp(0.0, double.infinity);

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
          'Pesan Tiket',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Airline Logo & Route (persis Figma 13.png)
            AirlineLogo(airline: f.airline, width: 165, height: 60),
            const SizedBox(height: 10),
            Text(
              '${f.from}-${f.to}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 20),

            // Schedule Summary Table Card (persis Figma 13.png)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCDCDC),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Hari',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Kelas',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Waktu',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            formatIndonesianDayName(f.departure),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            cabinClassShortLabel(widget.cabinClass),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            formatTimeDot(f.departure),
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Nama lengkap Box (matching Figma 13.png)
            _FigmaBorderedInputCard(
              label: 'Nama lengkap',
              controller: _nameCtrl,
              hintText: 'Masukkan nama sesuai KTP/Paspor',
            ),
            const SizedBox(height: 14),

            // Nomor Telpon Box (matching Figma 13.png)
            _FigmaBorderedInputCard(
              label: 'Nomor Telpon',
              controller: _phoneCtrl,
              hintText: '08xx-xxxx-xxxx',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 18),

            // Traveloka Add-ons Card: Seat Selection, Extra Baggage, Insurance, Promo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tambahan Perjalanan (Opsional)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Seat Selection Row
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(
                      Icons.event_seat_rounded,
                      color: AppColors.primaryBlue,
                    ),
                    title: const Text(
                      'Nomor Kursi',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('Kursi terpilih: $_selectedSeat'),
                    trailing: TextButton(
                      onPressed: _openSeatPicker,
                      child: const Text('Pilih Kursi'),
                    ),
                  ),
                  const Divider(height: 1),
                  // Extra Baggage
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeTrackColor: AppColors.primaryBlue,
                    title: const Text(
                      'Bagasi Tambahan (+10 kg)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    subtitle: Text(
                      '+${formatCurrency(_extraBaggageCost, currency: appState.currency)}/org',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _extraBaggage,
                    onChanged: (v) => setState(() => _extraBaggage = v),
                  ),
                  // Travel Insurance
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeTrackColor: AppColors.primaryBlue,
                    title: const Text(
                      'Asuransi Perjalanan GoProtect',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    subtitle: Text(
                      '+${formatCurrency(_insuranceCost, currency: appState.currency)}/org (Delay & Bagasi)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _travelInsurance,
                    onChanged: (v) => setState(() => _travelInsurance = v),
                  ),
                  const Divider(height: 12),
                  // Promo Code input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Kode promo (cth: TRAVELSALE50)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => _applyPromo(context),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(86, 40),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text(
                            'Pakai',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (discount > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Diskon Promo (${appState.appliedPromoCode})',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '-${formatCurrency(discount, currency: appState.currency)}',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Total Pembayaran Row (persis Figma 13.png)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Pembayaran:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  formatCurrency(finalTotal, currency: appState.currency),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Lanjut Pembayaran CTA Button (persis Figma 13.png)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final name = _nameCtrl.text.trim();
                  final phone = _phoneCtrl.text.trim();
                  if (name.isEmpty || phone.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Nama lengkap dan nomor telepon wajib diisi.'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PaymentPage(
                        flight: f,
                        passengerName: name,
                        phone: phone,
                        passengers: widget.passengers,
                        cabinClass: widget.cabinClass,
                        totalPrice: finalTotal,
                        seatNumber: _selectedSeat,
                        hasExtraBaggage: _extraBaggage,
                        hasInsurance: _travelInsurance,
                        promoCode: appState.appliedPromoCode,
                        discountAmount: discount,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ctaBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Lanjut Pembayaran',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FigmaBorderedInputCard extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;

  const _FigmaBorderedInputCard({
    required this.label,
    required this.controller,
    required this.hintText,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF111111), width: 3),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textDark,
            ),
          ),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textDark,
            ),
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontWeight: FontWeight.normal,
              ),
              contentPadding: const EdgeInsets.only(top: 10, bottom: 6),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black87, width: 1.2),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black87, width: 1.2),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.primaryBlue, width: 1.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Aircraft Seat Map Bottom Sheet (Traveloka feature!)
class _SeatPickerSheet extends StatefulWidget {
  final String initialSeat;

  const _SeatPickerSheet({required this.initialSeat});

  @override
  State<_SeatPickerSheet> createState() => _SeatPickerSheetState();
}

class _SeatPickerSheetState extends State<_SeatPickerSheet> {
  late String _selected;
  static const _occupied = {'11B', '12C', '13A', '14D', '15F', '16B'};
  static const _cols = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSeat;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Pilih Kursi Pesawat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SeatLegend(color: Colors.white, border: true, label: 'Tersedia'),
                const SizedBox(width: 16),
                _SeatLegend(color: AppColors.primaryBlue, label: 'Dipilih'),
                const SizedBox(width: 16),
                _SeatLegend(color: Colors.grey.shade300, label: 'Terisi'),
              ],
            ),
            const SizedBox(height: 16),
            for (int row = 11; row <= 16; row++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int c = 0; c < _cols.length; c++) ...[
                      if (c == 3)
                        SizedBox(
                          width: 28,
                          child: Center(
                            child: Text(
                              '$row',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      _buildSeatTile('$row${_cols[c]}'),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              child: Text('Konfirmasi Kursi $_selected'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatTile(String code) {
    final isOccupied = _occupied.contains(code);
    final isSelected = _selected == code;

    return GestureDetector(
      onTap: isOccupied ? null : () => setState(() => _selected = code),
      child: Container(
        width: 38,
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: isOccupied
              ? Colors.grey.shade300
              : isSelected
                  ? AppColors.primaryBlue
                  : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isOccupied
                ? Colors.grey.shade300
                : isSelected
                    ? AppColors.primaryBlue
                    : Colors.grey.shade400,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          code,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isOccupied
                ? Colors.grey.shade500
                : isSelected
                    ? Colors.white
                    : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  final Color color;
  final bool border;
  final String label;

  const _SeatLegend({
    required this.color,
    this.border = false,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: border ? Border.all(color: Colors.grey.shade400) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
