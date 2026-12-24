import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';

class PaymentHistoryPage extends StatelessWidget {
  const PaymentHistoryPage({super.key});

  String _formatDate(DateTime d) => '${_two(d.day)}-${_two(d.month)}-${d.year}';
  String _formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';
  String _two(int n) => n.toString().padLeft(2, '0');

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
    final allBookings = appState.bookings;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pembayaran')),
      body: allBookings.isEmpty
          ? const Center(
              child: Text('Belum ada riwayat pembayaran.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: allBookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final b = allBookings[allBookings.length - 1 - index];
                final isCompleted = b.flight.departure.isBefore(DateTime.now());
                return Card(
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isCompleted ? Colors.green : Colors.blue,
                      child: Icon(
                        isCompleted ? Icons.check_circle : Icons.flight_takeoff,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(b.flight.airline),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${b.flight.from} → ${b.flight.to}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '${_formatDate(b.flight.departure)} ${_formatTime(b.flight.departure)}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          'Kode: ${b.id}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatCurrency(b.totalPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? Colors.green[100]
                                : Colors.blue[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isCompleted ? 'Selesai' : 'Upcoming',
                            style: TextStyle(
                              fontSize: 11,
                              color: isCompleted
                                  ? Colors.green[700]
                                  : Colors.blue[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => _PaymentHistoryDetailSheet(booking: b),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _DetailRow(
    this.label,
    this.value, {
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryDetailSheet extends StatelessWidget {
  final Booking booking;
  const _PaymentHistoryDetailSheet({required this.booking});

  String _formatDate(DateTime d) => '${_two(d.day)}-${_two(d.month)}-${d.year}';
  String _formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';
  String _two(int n) => n.toString().padLeft(2, '0');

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

  String _paymentLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.visa:
        return 'Visa';
      case PaymentMethod.masterCard:
        return 'Mastercard';
      case PaymentMethod.atm:
        return 'ATM / VA';
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.payLater:
        return 'TPayLater';
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final isCompleted = b.flight.departure.isBefore(DateTime.now());

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: isCompleted ? Colors.green : Colors.blue,
                  child: Icon(
                    isCompleted ? Icons.check_circle : Icons.flight_takeoff,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  isCompleted ? 'Perjalanan Selesai' : 'Perjalanan Mendatang',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Detail Penerbangan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.flight.airline,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Berangkat',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              _formatTime(b.flight.departure),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${b.flight.fromAirport} (${b.flight.from})',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_forward),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Tiba',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              _formatTime(b.flight.arrival),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${b.flight.toAirport} (${b.flight.to})',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatDate(b.flight.departure),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Detail Pemesanan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              _DetailRow('Kode Booking', b.id),
              _DetailRow('Nama Penumpang', b.passengerName),
              _DetailRow('Nomor Telepon', b.phone),
              _DetailRow('Jumlah Penumpang', '${b.passengers} orang'),
              _DetailRow('Kelas Penerbangan', _cabinClassLabel(b.cabinClass)),
              const SizedBox(height: 16),
              Text(
                'Detail Pembayaran',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              _DetailRow(
                'Metode Pembayaran',
                b.viaPayLater ? 'TPayLater' : _paymentLabel(b.paymentMethod),
              ),
              _DetailRow(
                'Total',
                _formatCurrency(b.totalPrice),
                isBold: true,
              ),
              _DetailRow(
                'Tanggal Pemesanan',
                '${_formatDate(b.bookedAt)} ${_formatTime(b.bookedAt)}',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
