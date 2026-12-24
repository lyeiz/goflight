import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/airline_logo.dart';
import 'flight_detail_page.dart';

/// Choose your Flight Page persis sesuai DESAIN APPS/Tampilan Icon Flight/9.png
/// + Filter/Sort Traveloka-style
class FlightListPage extends StatefulWidget {
  final String from;
  final String to;
  final DateTime departure;
  final List<Flight> flights;
  final int passengers;
  final CabinClass cabinClass;

  const FlightListPage({
    super.key,
    required this.from,
    required this.to,
    required this.departure,
    required this.flights,
    this.passengers = 1,
    this.cabinClass = CabinClass.economy,
  });

  @override
  State<FlightListPage> createState() => _FlightListPageState();
}

class _FlightListPageState extends State<FlightListPage> {
  String _selectedSort = 'Semua';

  static const List<String> _filters = [
    'Semua',
    'Termurah',
    'Tercepat',
    'Berangkat Pagi',
    'Promo',
  ];

  List<Flight> get _displayedFlights {
    final list = List<Flight>.from(widget.flights);
    switch (_selectedSort) {
      case 'Termurah':
        list.sort(
          (a, b) => a
              .getPriceForClass(widget.cabinClass)
              .compareTo(b.getPriceForClass(widget.cabinClass)),
        );
        break;
      case 'Tercepat':
        list.sort((a, b) => a.duration.compareTo(b.duration));
        break;
      case 'Berangkat Pagi':
        return list.where((f) => f.departure.hour < 12).toList();
      case 'Promo':
        final promos = list.where((f) => f.isPromo).toList();
        return promos.isNotEmpty ? promos : list;
      default:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final flights = _displayedFlights;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Blue Header matching Tampilan Icon Flight/9.png
          Container(
            width: double.infinity,
            color: AppColors.primaryBlue,
            padding: EdgeInsets.fromLTRB(
              10,
              MediaQuery.of(context).padding.top + 12,
              18,
              20,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.from}-${widget.to}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatIndonesianShortDate(widget.departure)} · ${widget.passengers} org · ${cabinClassLabel(widget.cabinClass).toLowerCase()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Title: Choose your Flight
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: Text(
              'Choose your Flight',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ),

          // Traveloka Filter Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final selected = f == _selectedSort;
                return ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedSort = f),
                  selectedColor: AppColors.primaryBlue,
                  backgroundColor: const Color(0xFFF3F4F6),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide.none,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Column Labels: Pesawat yang tersedia | Waktu (persis Figma 9.png)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pesawat yang tersedia',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  'Waktu',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Flight List Items (persis Figma 9.png)
          Expanded(
            child: flights.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada penerbangan yang sesuai filter.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: flights.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: Colors.grey.shade200, height: 1),
                    itemBuilder: (context, index) {
                      final flight = flights[index];
                      final classPrice =
                          flight.getPriceForClass(widget.cabinClass);

                      return RepaintBoundary(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FlightDetailPage(
                                  flight: flight,
                                  passengers: widget.passengers,
                                  cabinClass: widget.cabinClass,
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 18,
                            ),
                            child: Row(
                              children: [
                                // Airline Logo (Garuda, Batik Air, Lion Air, etc.)
                                AirlineLogo(
                                  airline: flight.airline,
                                  width: 96,
                                  height: 42,
                                ),
                                const SizedBox(width: 12),
                                // Center Airline Name + Price + Perks
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        flight.airline,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        formatFlightListPrice(
                                          classPrice,
                                          currency: appState.currency,
                                        ),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            flight.isDirect
                                                ? 'Langsung · ${formatDuration(flight.duration)}'
                                                : '1 Transit · ${formatDuration(flight.duration)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          if (flight.isPromo) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFF0DB),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'PROMO',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFFD97706),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Departure Time (06.00, 07.00, 09.30)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatTimeDot(flight.departure),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tiba ${formatTimeDot(flight.arrival)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
