import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import 'payment_page.dart';

class BookingFormPage extends StatefulWidget {
  final Flight flight;
  final int passengers;
  final CabinClass cabinClass;
  const BookingFormPage({
    super.key,
    required this.flight,
    required this.passengers,
    required this.cabinClass,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _nameController.text = appState.userName;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => '${_two(d.day)}-${_two(d.month)}-${d.year}';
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

  @override
  Widget build(BuildContext context) {
    final f = widget.flight;

    // Hitung harga berdasarkan cabin class
    double basePricePerPassenger = f.getPriceForClass(widget.cabinClass);

    // Aplikasikan diskon jika ada
    double pricePerPassenger = basePricePerPassenger;
    if (f.isPromo && f.discountPercentage != null) {
      pricePerPassenger =
          basePricePerPassenger * (1 - (f.discountPercentage! / 100));
    }

    final totalPrice = pricePerPassenger * widget.passengers;
    final appState = AppStateScope.of(context);
    final seatsLeft = appState.seatsAvailable(f, widget.cabinClass);

    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Tiket')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            child: ListTile(
              title: Text(f.airline),
              subtitle: Text(
                '${f.fromAirport} (${f.from}) → ${f.toAirport} (${f.to})\n${_formatDate(f.departure)} ${_formatTime(f.departure)}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kelas: ${_cabinClassLabel(widget.cabinClass)} - Penumpang: ${widget.passengers} - Sisa kursi: $seatsLeft',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Nomor Telepon'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                _formatCurrency(totalPrice),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty ||
                    _phoneController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Lengkapi data penumpang terlebih dahulu',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PaymentPage(
                      flight: f,
                      passengers: widget.passengers,
                      cabinClass: widget.cabinClass,
                      name: _nameController.text.trim(),
                      phone: _phoneController.text.trim(),
                    ),
                  ),
                );
              },
              child: const Text('Lanjut Pembayaran'),
            ),
          ),
        ],
      ),
    );
  }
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
