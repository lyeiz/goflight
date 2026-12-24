import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import '../models/models.dart';
import 'contact_support_page.dart';
import 'rating_review_page.dart';

class MyTripsPage extends StatefulWidget {
  const MyTripsPage({super.key});

  @override
  State<MyTripsPage> createState() => _MyTripsPageState();
}

class _MyTripsPageState extends State<MyTripsPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Penerbangan Anda'),
      ),
      body: _TripsList(bookings: appState.bookings),
    );
  }
}

class _TripsList extends StatelessWidget {
  final List<Booking> bookings;
  const _TripsList({required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(child: Text('Tidak ada penerbangan.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final b = bookings[index];
        return Card(
          elevation: 2,
          child: ListTile(
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _statusDot(b.flight.status),
                const SizedBox(height: 4),
                Text(
                  _getStatusLabel(b.flight.status),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _statusColorHelper(b.flight.status),
                  ),
                ),
              ],
            ),
            title: Text(b.flight.airline),
            subtitle: Text(
              '${b.flight.fromAirport} (${b.flight.from}) → ${b.flight.toAirport} (${b.flight.to})\n'
              '${_formatDate(b.flight.departure)} ${_formatTime(b.flight.departure)}\n'
              '${b.passengers} penumpang - ${_cabinClassLabel(b.cabinClass)}',
            ),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatCurrency(b.totalPrice),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                if (b.viaPayLater)
                  const Text(
                    'TPayLater',
                    style: TextStyle(fontSize: 12, color: Colors.blue),
                  ),
              ],
            ),
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => _TripDetailSheet(booking: b),
              );
            },
          ),
        );
      },
    );
  }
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

String _getStatusLabel(FlightStatusType status) {
  switch (status) {
    case FlightStatusType.onTime:
      return 'On Time';
    case FlightStatusType.delayed:
      return 'Delayed';
    case FlightStatusType.cancelled:
      return 'Cancelled';
    default:
      return 'Unknown';
  }
}

Color _statusColorHelper(FlightStatusType status) {
  switch (status) {
    case FlightStatusType.onTime:
      return Colors.green;
    case FlightStatusType.delayed:
      return Colors.orange;
    case FlightStatusType.cancelled:
      return Colors.red;
    default:
      return Colors.grey;
  }
}

class _TripDetailSheet extends StatelessWidget {
  final Booking booking;
  const _TripDetailSheet({required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  b.flight.airline,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Column(
                  children: [
                    _statusDot(b.flight.status),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusLabel(b.flight.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _statusColorHelper(b.flight.status),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
                '${b.flight.fromAirport} (${b.flight.from}) → ${b.flight.toAirport} (${b.flight.to})'),
            Text(
              '${_formatDate(b.flight.departure)} ${_formatTime(b.flight.departure)}',
            ),
            const SizedBox(height: 8),
            Text('Kode Booking: ${b.id}'),
            Text('Nama: ${b.passengerName}'),
            Text('Telp: ${b.phone}'),
            Text('Penumpang: ${b.passengers}'),
            Text('Kelas: ${_cabinClassLabel(b.cabinClass)}'),
            const SizedBox(height: 4),
            Text(
              'Metode: ${b.viaPayLater ? 'TPayLater' : _paymentLabel(b.paymentMethod)}',
            ),
            const SizedBox(height: 4),
            Text('Total: ${_formatCurrency(b.totalPrice)}'),
            const SizedBox(height: 16),
            if (b.rating == null && b.flight.departure.isBefore(DateTime.now()))
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RatingReviewPage(booking: b),
                        ),
                      );
                    },
                    icon: const Icon(Icons.star_outline),
                    label: const Text('Beri Rating & Review'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              )
            else if (b.rating != null)
              Column(
                children: [
                  Card(
                    color: Colors.amber[50],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('Rating Anda: ',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < b.rating!
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.orange,
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                          if (b.reviewText != null &&
                              b.reviewText!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(b.reviewText!,
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ContactSupportPage(),
                      ),
                    );
                  },
                  child: const Text('Hubungi Layanan'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () {
                    final appState = AppStateScope.of(context);
                    final isUpcoming =
                        b.flight.departure.isAfter(DateTime.now().subtract(
                      const Duration(hours: 24),
                    ));

                    if (!isUpcoming) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Tidak bisa membatalkan tiket yang sudah terbang atau akan terbang dalam 24 jam',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Batalkan Tiket?'),
                        content: const Text(
                          'Apakah Anda yakin ingin membatalkan tiket ini? '
                          'Dana akan dikembalikan ke akun Anda.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Tidak'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () {
                              appState.cancelBooking(b.id);
                              Navigator.of(ctx).pop();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Tiket ${b.id} berhasil dibatalkan. Dana akan dikembalikan dalam 3-5 hari kerja.',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            child: const Text('Ya, Batalkan'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Batalkan Tiket'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function for status indicator dot
Widget _statusDot(FlightStatusType status) {
  Color color;
  switch (status) {
    case FlightStatusType.onTime:
      color = Colors.green;
      break;
    case FlightStatusType.delayed:
      color = Colors.orange;
      break;
    case FlightStatusType.cancelled:
      color = Colors.red;
      break;
    default:
      color = Colors.grey;
  }
  return Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
    ),
  );
}
