import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import 'booking_form_page.dart';
import '../models/models.dart';

class IdleFlightsListPage extends StatelessWidget {
  const IdleFlightsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final idleFlights = appState.idleFlights;

    return Scaffold(
      appBar: AppBar(title: const Text('Semua Idle Flights')),
      body: idleFlights.isEmpty
          ? const Center(child: Text('Tidak ada idle flights'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: idleFlights.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final f = idleFlights[index];
                return _IdleFlightCard(
                  flight: f,
                  onBook: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingFormPage(
                          flight: f,
                          passengers: 1,
                          cabinClass: f.cabinClass,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _IdleFlightCard extends StatelessWidget {
  final Flight flight;
  final VoidCallback onBook;

  const _IdleFlightCard({
    required this.flight,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  flight.airline,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'IDLE',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${flight.from} → ${flight.to}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              '${flight.departure.hour.toString().padLeft(2, '0')}:${flight.departure.minute.toString().padLeft(2, '0')} - ${flight.arrival.hour.toString().padLeft(2, '0')}:${flight.arrival.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onBook,
                child: const Text('Pesan Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
