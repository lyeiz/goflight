/// Database bandara, kota, dan negara untuk Go Flight
class AirportDestination {
  final String city;
  final String country;
  final String code;
  final String airportName;
  final bool isDomestic;
  final int baseFlightMinutes;
  final double baseEconomyPrice;

  const AirportDestination({
    required this.city,
    required this.country,
    required this.code,
    required this.airportName,
    required this.isDomestic,
    required this.baseFlightMinutes,
    required this.baseEconomyPrice,
  });

  String get displayLabel => city;
  String get fullSubtitle => '$code · $airportName';
}

const List<AirportDestination> AIRPORT_DESTINATIONS = [
  // Indonesia (Domestik)
  AirportDestination(
    city: 'Jakarta',
    country: 'Indonesia',
    code: 'CGK',
    airportName: 'Soekarno-Hatta International Airport',
    isDomestic: true,
    baseFlightMinutes: 90,
    baseEconomyPrice: 950000,
  ),
  AirportDestination(
    city: 'Bali',
    country: 'Indonesia',
    code: 'DPS',
    airportName: 'I Gusti Ngurah Rai International Airport',
    isDomestic: true,
    baseFlightMinutes: 115,
    baseEconomyPrice: 1150000,
  ),
  AirportDestination(
    city: 'Surabaya',
    country: 'Indonesia',
    code: 'SUB',
    airportName: 'Juanda International Airport',
    isDomestic: true,
    baseFlightMinutes: 90,
    baseEconomyPrice: 890000,
  ),
  AirportDestination(
    city: 'Yogyakarta',
    country: 'Indonesia',
    code: 'YIA',
    airportName: 'Yogyakarta International Airport',
    isDomestic: true,
    baseFlightMinutes: 75,
    baseEconomyPrice: 780000,
  ),
  AirportDestination(
    city: 'Kalimantan',
    country: 'Indonesia',
    code: 'BPN',
    airportName: 'Sultan Aji Muhammad Sulaiman Sepinggan',
    isDomestic: true,
    baseFlightMinutes: 130,
    baseEconomyPrice: 1250000,
  ),
  AirportDestination(
    city: 'Manado',
    country: 'Indonesia',
    code: 'MDC',
    airportName: 'Sam Ratulangi International Airport',
    isDomestic: true,
    baseFlightMinutes: 195,
    baseEconomyPrice: 1650000,
  ),
  AirportDestination(
    city: 'Medan',
    country: 'Indonesia',
    code: 'KNO',
    airportName: 'Kualanamu International Airport',
    isDomestic: true,
    baseFlightMinutes: 140,
    baseEconomyPrice: 1320000,
  ),
  AirportDestination(
    city: 'Makassar',
    country: 'Indonesia',
    code: 'UPG',
    airportName: 'Sultan Hasanuddin International Airport',
    isDomestic: true,
    baseFlightMinutes: 145,
    baseEconomyPrice: 1380000,
  ),
  // Internasional (matching Figma list + Traveloka favorites)
  AirportDestination(
    city: 'Jepang',
    country: 'Jepang',
    code: 'NRT',
    airportName: 'Narita International Airport (Tokyo)',
    isDomestic: false,
    baseFlightMinutes: 450,
    baseEconomyPrice: 2499000,
  ),
  AirportDestination(
    city: 'Tokyo',
    country: 'Jepang',
    code: 'NRT',
    airportName: 'Narita International Airport',
    isDomestic: false,
    baseFlightMinutes: 450,
    baseEconomyPrice: 2499000,
  ),
  AirportDestination(
    city: 'Singapore',
    country: 'Singapore',
    code: 'SIN',
    airportName: 'Singapore Changi Airport',
    isDomestic: false,
    baseFlightMinutes: 110,
    baseEconomyPrice: 1240000,
  ),
  AirportDestination(
    city: 'Malaysia',
    country: 'Malaysia',
    code: 'KUL',
    airportName: 'Kuala Lumpur International Airport',
    isDomestic: false,
    baseFlightMinutes: 125,
    baseEconomyPrice: 1180000,
  ),
  AirportDestination(
    city: 'Arab Saudi',
    country: 'Arab Saudi',
    code: 'JED',
    airportName: 'King Abdulaziz International Airport (Jeddah)',
    isDomestic: false,
    baseFlightMinutes: 570,
    baseEconomyPrice: 6850000,
  ),
  AirportDestination(
    city: 'China',
    country: 'China',
    code: 'PVG',
    airportName: 'Shanghai Pudong International Airport',
    isDomestic: false,
    baseFlightMinutes: 390,
    baseEconomyPrice: 3650000,
  ),
  AirportDestination(
    city: 'Belanda',
    country: 'Belanda',
    code: 'AMS',
    airportName: 'Amsterdam Airport Schiphol',
    isDomestic: false,
    baseFlightMinutes: 840,
    baseEconomyPrice: 8950000,
  ),
  AirportDestination(
    city: 'Brasil',
    country: 'Brasil',
    code: 'GRU',
    airportName: 'Sao Paulo Guarulhos International Airport',
    isDomestic: false,
    baseFlightMinutes: 1080,
    baseEconomyPrice: 11450000,
  ),
  AirportDestination(
    city: 'Bangkok',
    country: 'Thailand',
    code: 'BKK',
    airportName: 'Suvarnabhumi International Airport',
    isDomestic: false,
    baseFlightMinutes: 210,
    baseEconomyPrice: 1890000,
  ),
  AirportDestination(
    city: 'Seoul',
    country: 'Korea Selatan',
    code: 'ICN',
    airportName: 'Incheon International Airport',
    isDomestic: false,
    baseFlightMinutes: 420,
    baseEconomyPrice: 3450000,
  ),
  AirportDestination(
    city: 'Dubai',
    country: 'Uni Emirat Arab',
    code: 'DXB',
    airportName: 'Dubai International Airport',
    isDomestic: false,
    baseFlightMinutes: 480,
    baseEconomyPrice: 5400000,
  ),
  AirportDestination(
    city: 'London',
    country: 'Inggris',
    code: 'LHR',
    airportName: 'London Heathrow Airport',
    isDomestic: false,
    baseFlightMinutes: 870,
    baseEconomyPrice: 9200000,
  ),
];

/// Cari destinasi berdasarkan nama kota/negara/kode bandara
AirportDestination findDestination(String query) {
  final q = query.trim().toLowerCase();
  if (q == 'indonesia') {
    return AIRPORT_DESTINATIONS.first; // Jakarta (CGK)
  }
  for (final d in AIRPORT_DESTINATIONS) {
    if (d.city.toLowerCase() == q ||
        d.country.toLowerCase() == q ||
        d.code.toLowerCase() == q) {
      return d;
    }
  }
  return AirportDestination(
    city: query,
    country: query,
    code: query.length >= 3 ? query.substring(0, 3).toUpperCase() : 'INT',
    airportName: '$query International Airport',
    isDomestic: false,
    baseFlightMinutes: 240,
    baseEconomyPrice: 2499000,
  );
}
