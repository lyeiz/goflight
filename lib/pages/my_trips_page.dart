import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/airline_logo.dart';
import 'eticket_page.dart';
import 'rating_review_page.dart';
import 'search_page.dart';

/// My Trips / Upcoming Trips Page sesuai PDF page 20 + fungsi lengkap Traveloka
/// (Upcoming, Completed Trips, Cancelled Trips, Refunds)
class MyTripsPage extends StatelessWidget {
  const MyTripsPage({super.key});

  void _confirmCancel(BuildContext context, Booking booking) {
    final appState = AppStateScope.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Batalkan Pesanan?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah Anda yakin ingin membatalkan tiket ${booking.flight.airline} (${booking.flight.from} → ${booking.flight.to})?\n\nAnda dapat mengajukan refund setelah pembatalan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.cancelBooking(booking.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pesanan berhasil dibatalkan.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              minimumSize: const Size(110, 40),
            ),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }

  void _openCategoryList(
    BuildContext context, {
    required String title,
    required BookingStatus status,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _TripCategoryListPage(title: title, status: status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final upcoming = appState.activeBookings;
    final completedCount = appState.completedBookings.length;
    final cancelledCount = appState.cancelledBookings.length;
    final refundCount = appState.refundedBookings.length;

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
          'Upcoming Trips',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
        children: [
          // Highlight Upcoming Trip(s) matching PDF page 20 + actionable Traveloka controls
          if (upcoming.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.luggage_rounded,
                    size: 52,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum ada perjalanan mendatang',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Cari tiket pesawat terbaik untuk liburan atau perjalanan bisnismu sekarang.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 190,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SearchPage()),
                        );
                      },
                      child: const Text('Cari Penerbangan'),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (final b in upcoming)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppShadows.card,
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Departure',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              '${b.flight.from} → ${b.flight.to}',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${formatDayMonthYear(b.flight.departure)} · ${formatTimeDot(b.flight.departure)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        AirlineLogo(
                          airline: b.flight.airline,
                          width: 82,
                          height: 36,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: b.checkedIn
                                ? Colors.green.shade50
                                : const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            b.checkedIn
                                ? 'Checked-In · Kursi ${b.seatNumber}'
                                : 'Kode: ${b.id} · Kursi ${b.seatNumber}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: b.checkedIn
                                  ? Colors.green.shade700
                                  : AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ETicketPage(booking: b),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              backgroundColor: AppColors.ctaBlue,
                            ),
                            child: const Text(
                              'Lihat e-Tiket',
                              style: TextStyle(fontSize: 13.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 42,
                          child: OutlinedButton(
                            onPressed: () => _confirmCancel(context, b),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(96, 42),
                              foregroundColor: AppColors.errorRed,
                              side: const BorderSide(color: AppColors.errorRed),
                            ),
                            child: const Text(
                              'Batalkan',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],

          const SizedBox(height: 10),

          // Category Menu Rows matching PDF page 20:
          // Completed Trips > | Cancelled Trips > | Refunds >
          _TripCategoryRow(
            icon: Icons.access_time_rounded,
            title: 'Completed Trips',
            count: completedCount,
            onTap: () => _openCategoryList(
              context,
              title: 'Completed Trips',
              status: BookingStatus.completed,
            ),
          ),
          const Divider(height: 1, color: Colors.black54),
          _TripCategoryRow(
            icon: Icons.close_rounded,
            title: 'Cancelled Trips',
            count: cancelledCount,
            onTap: () => _openCategoryList(
              context,
              title: 'Cancelled Trips',
              status: BookingStatus.cancelled,
            ),
          ),
          const Divider(height: 1, color: Colors.black54),
          _TripCategoryRow(
            icon: Icons.replay_rounded,
            title: 'Refunds',
            count: refundCount,
            onTap: () => _openCategoryList(
              context,
              title: 'Refunds',
              status: BookingStatus.refunded,
            ),
          ),
          const Divider(height: 1, color: Colors.black54),
        ],
      ),
    );
  }
}

class _TripCategoryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final VoidCallback onTap;

  const _TripCategoryRow({
    required this.icon,
    required this.title,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF111111)),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),
            if (count > 0)
              Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 26,
              color: AppColors.textDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCategoryListPage extends StatelessWidget {
  final String title;
  final BookingStatus status;

  const _TripCategoryListPage({required this.title, required this.status});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final list = appState.bookings.where((b) => b.status == status).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: Text(title),
      ),
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Belum ada data untuk $title.',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final b = list[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AirlineLogo(
                            airline: b.flight.airline,
                            width: 84,
                            height: 32,
                          ),
                          Text(
                            formatCurrency(
                              b.totalPrice,
                              currency: appState.currency,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${b.flight.from} (${b.flight.fromAirport}) → ${b.flight.to} (${b.flight.toAirport})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatDayMonthYear(b.flight.departure)} · Kode ${b.id}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (status == BookingStatus.completed)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ETicketPage(booking: b),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                ),
                                child: const Text('Lihat e-Tiket'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          RatingReviewPage(booking: b),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                ),
                                child: Text(
                                  b.rating != null
                                      ? 'Rating ${b.rating!.toInt()}★'
                                      : 'Beri Rating',
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (status == BookingStatus.cancelled)
                        ElevatedButton(
                          onPressed: () {
                            appState.requestRefund(b.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pengajuan refund diproses! Dana akan dikembalikan ke metode pembayaran awal.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 42),
                          ),
                          child: const Text('Ajukan Refund'),
                        )
                      else if (status == BookingStatus.refunded)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '✓ Refund disetujui (${formatCurrency(b.totalPrice, currency: appState.currency)})',
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
