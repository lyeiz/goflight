import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'eticket_page.dart';

class PaymentHistoryPage extends StatelessWidget {
  const PaymentHistoryPage({super.key});

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.upcoming:
        return 'Upcoming';
      case BookingStatus.completed:
        return 'Selesai';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
      case BookingStatus.refunded:
        return 'Refunded';
    }
  }

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.upcoming:
        return AppColors.primaryBlue;
      case BookingStatus.completed:
        return Colors.green.shade700;
      case BookingStatus.cancelled:
        return AppColors.errorRed;
      case BookingStatus.refunded:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final allBookings = appState.bookings;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: const Text('Riwayat Pembayaran'),
      ),
      body: allBookings.isEmpty
          ? const Center(
              child: Text(
                'Belum ada riwayat pembayaran.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: allBookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final b = allBookings[index];
                final badgeColor = _statusColor(b.status);

                return RepaintBoundary(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppShadows.soft,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: badgeColor.withValues(alpha: 0.14),
                        child: Icon(
                          b.status == BookingStatus.completed
                              ? Icons.check_circle_rounded
                              : Icons.flight_takeoff_rounded,
                          color: badgeColor,
                        ),
                      ),
                      title: Text(
                        b.flight.airline,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${b.flight.from} → ${b.flight.to}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          Text(
                            '${formatDayMonthYear(b.flight.departure)} · ${formatTimeDot(b.flight.departure)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            'Kode: ${b.id}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatCurrency(
                              b.totalPrice,
                              currency: appState.currency,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _statusLabel(b.status),
                              style: TextStyle(
                                fontSize: 11,
                                color: badgeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(22)),
                          ),
                          builder: (_) =>
                              _PaymentHistoryDetailSheet(booking: b),
                        );
                      },
                    ),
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

  const _DetailRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: AppColors.textDark,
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

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final b = booking;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Detail Transaksi ${b.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            _DetailRow('Maskapai', b.flight.airline),
            _DetailRow(
              'Rute',
              '${b.flight.from} (${b.flight.fromAirport}) → ${b.flight.to} (${b.flight.toAirport})',
            ),
            _DetailRow('Penumpang', '${b.passengerName} (${b.passengers} org)'),
            _DetailRow('Kelas', cabinClassLabel(b.cabinClass)),
            _DetailRow('Kursi', b.seatNumber),
            _DetailRow(
              'Metode Pembayaran',
              b.viaPayLater ? 'TPayLater' : paymentMethodLabel(b.paymentMethod),
            ),
            _DetailRow(
              'Total Bayar',
              formatCurrency(b.totalPrice, currency: appState.currency),
              isBold: true,
            ),
            _DetailRow(
              'Tanggal Transaksi',
              '${formatDayMonthYear(b.bookedAt)} ${formatTimeDot(b.bookedAt)}',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ETicketPage(booking: b),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Lihat e-Tiket'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
