import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import 'receipt_page.dart';

// Model untuk menyimpan kartu pembayaran yang sudah terdaftar
class SavedPaymentCard {
  final String id;
  final PaymentMethod method;
  final String lastDigits;
  final String cardholderName;
  final bool isDefault;

  SavedPaymentCard({
    required this.id,
    required this.method,
    required this.lastDigits,
    required this.cardholderName,
    required this.isDefault,
  });
}

class PaymentPage extends StatefulWidget {
  final Flight flight;
  final int passengers;
  final CabinClass cabinClass;
  final String name;
  final String phone;
  const PaymentPage({
    super.key,
    required this.flight,
    required this.passengers,
    required this.cabinClass,
    required this.name,
    required this.phone,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late PaymentMethod _method = PaymentMethod.visa;
  bool _usePayLater = false;
  String? _selectedCardId;

  // Daftar kartu pembayaran yang sudah tersimpan
  late List<SavedPaymentCard> _savedCards = [
    SavedPaymentCard(
      id: 'card_1',
      method: PaymentMethod.visa,
      lastDigits: '4242',
      cardholderName: 'JOHN TRAVELER',
      isDefault: true,
    ),
  ];

  String _formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';
  String _two(int n) => n.toString().padLeft(2, '0');

  String _cabinClassLabel(CabinClass c) {
    switch (c) {
      case CabinClass.economy:
        return 'Ekonomi';
      case CabinClass.firstClass:
        return 'Premium / First';
      case CabinClass.business:
        return 'Bisnis';
    }
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.visa:
        return 'Kartu Kredit Visa';
      case PaymentMethod.masterCard:
        return 'Kartu Kredit Mastercard';
      case PaymentMethod.atm:
        return 'Transfer ATM / VA';
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.payLater:
        return 'TPayLater';
    }
  }

  void _showAddPaymentMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Metode Pembayaran'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih jenis metode pembayaran:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildPaymentMethodOption(
                PaymentMethod.visa,
                'Kartu Kredit Visa',
                'Syarat & Ketentuan: Kartu Visa terdaftar atas nama Anda',
              ),
              _buildPaymentMethodOption(
                PaymentMethod.masterCard,
                'Kartu Kredit Mastercard',
                'Syarat & Ketentuan: Kartu Mastercard terdaftar atas nama Anda',
              ),
              _buildPaymentMethodOption(
                PaymentMethod.atm,
                'Transfer ATM / Virtual Account',
                'Syarat & Ketentuan: Rekening bank aktif dan verified',
              ),
              _buildPaymentMethodOption(
                PaymentMethod.qris,
                'QRIS',
                'Syarat & Ketentuan: Aplikasi e-wallet atau banking yang support QRIS',
              ),
              _buildPaymentMethodOption(
                PaymentMethod.eWallet,
                'E-Wallet',
                'Syarat & Ketentuan: Saldo e-wallet harus mencukupi',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption(
    PaymentMethod method,
    String title,
    String description,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _showPaymentRegistrationForm(method);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const Divider(height: 12),
          ],
        ),
      ),
    );
  }

  void _showPaymentRegistrationForm(PaymentMethod method) {
    final TextEditingController cardholderController = TextEditingController();
    final TextEditingController cardNumberController = TextEditingController();
    final TextEditingController expiryController = TextEditingController();
    final TextEditingController cvvController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Daftar ${_getPaymentMethodLabel(method)}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '⚠️ Data pembayaran Anda dienkripsi dan aman. Kami tidak menyimpan data sensitif kartu Anda.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cardholderController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik Kartu',
                  hintText: 'Sesuai dengan kartu',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cardNumberController,
                decoration: const InputDecoration(
                  labelText: 'Nomor Kartu / Rekening',
                  hintText: '16 digit untuk kartu kredit',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: expiryController,
                      decoration: const InputDecoration(
                        labelText: 'Bulan/Tahun',
                        hintText: 'MM/YY',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: cvvController,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        hintText: '3 digit',
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: true,
                onChanged: null,
                title: const Text('Jadikan metode pembayaran default'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (cardholderController.text.isEmpty ||
                  cardNumberController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Harap isi semua data')),
                );
                return;
              }

              // Simulasi penambahan kartu
              final newCard = SavedPaymentCard(
                id: 'card_${_savedCards.length + 1}',
                method: method,
                lastDigits: cardNumberController.text.substring(
                  cardNumberController.text.length - 4,
                ),
                cardholderName: cardholderController.text.toUpperCase(),
                isDefault: false,
              );

              setState(() {
                _savedCards.add(newCard);
                _selectedCardId = newCard.id;
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Metode pembayaran berhasil ditambahkan: ${cardholderController.text}',
                  ),
                ),
              );
            },
            child: const Text('Simpan Metode Pembayaran'),
          ),
        ],
      ),
    );
  }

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

    // Hitung harga berdasarkan cabin class
    double basePricePerPassenger =
        widget.flight.getPriceForClass(widget.cabinClass);

    // Aplikasikan diskon jika ada
    double pricePerPassenger = basePricePerPassenger;
    if (widget.flight.isPromo && widget.flight.discountPercentage != null) {
      pricePerPassenger = basePricePerPassenger *
          (1 - (widget.flight.discountPercentage! / 100));
    }

    final total = pricePerPassenger * widget.passengers;
    final canUsePayLater = appState.payLater.available >= total;
    if (!canUsePayLater && _usePayLater) {
      _usePayLater = false;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ringkasan Penerbangan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Berangkat'),
                  Text(
                    _formatTime(widget.flight.departure),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(widget.flight.from),
                ],
              ),
              const Icon(Icons.arrow_forward),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiba'),
                  Text(
                    _formatTime(widget.flight.arrival),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(widget.flight.to),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Penumpang: ${widget.passengers} - Kelas: ${_cabinClassLabel(widget.cabinClass)}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          const Text(
            'Metode Pembayaran Tersimpan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_savedCards.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Tidak ada metode pembayaran tersimpan. Tambahkan metode pembayaran baru untuk melanjutkan.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ..._savedCards.map((card) => Card(
                  child: RadioListTile<String>(
                    value: card.id,
                    groupValue: _selectedCardId ?? _savedCards.first.id,
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_getPaymentMethodLabel(card.method)} •••• ${card.lastDigits}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                card.cardholderName,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        if (card.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Default',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.blue),
                            ),
                          ),
                      ],
                    ),
                    onChanged: (v) => setState(() => _selectedCardId = v),
                  ),
                )),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showAddPaymentMethodDialog,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Metode Pembayaran'),
            ),
          ),
          SwitchListTile(
            title: const Text('Bayar dengan TPayLater'),
            subtitle: Text(
              canUsePayLater
                  ? 'Limit tersedia: ${_formatCurrency(appState.payLater.available)}'
                  : 'Limit tidak mencukupi',
            ),
            value: _usePayLater,
            onChanged:
                canUsePayLater ? (v) => setState(() => _usePayLater = v) : null,
          ),
          const SizedBox(height: 16),
          const Text(
            'Ringkasan Harga',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '${_cabinClassLabel(widget.cabinClass)} x ${widget.passengers}:'),
              Text(_formatCurrency(basePricePerPassenger * widget.passengers)),
            ],
          ),
          if (widget.flight.isPromo &&
              widget.flight.discountPercentage != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    'Diskon ${widget.flight.discountPercentage?.toStringAsFixed(0)}%:'),
                Text(
                  '- ${_formatCurrency((basePricePerPassenger - pricePerPassenger) * widget.passengers)}',
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
          ],
          const Divider(height: 12),
          ListTile(
            title: const Text('Total'),
            trailing: Text(
              _formatCurrency(total),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedCardId == null && !_usePayLater
                  ? null
                  : () {
                      final selectedCard = _selectedCardId != null
                          ? _savedCards
                              .firstWhere((c) => c.id == _selectedCardId)
                          : null;

                      final booking = appState.createBooking(
                        flight: widget.flight,
                        name: widget.name,
                        phone: widget.phone,
                        passengers: widget.passengers,
                        cabinClass: widget.cabinClass,
                        method: _usePayLater
                            ? PaymentMethod.payLater
                            : selectedCard?.method ?? _method,
                        viaPayLater: _usePayLater,
                      );
                      if (booking == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Gagal membuat pemesanan. Kursi atau limit TPayLater tidak mencukupi.',
                            ),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => ReceiptPage(booking: booking),
                        ),
                      );
                    },
              child: const Text('Bayar'),
            ),
          ),
        ],
      ),
    );
  }
}
