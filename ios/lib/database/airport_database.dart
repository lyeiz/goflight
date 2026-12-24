/// Database Bandara dan Harga Penerbangan

// =====================
//  HARGA DASAR PER KELAS
// =====================
const double BASE_PRICE_ECONOMY = 5000000; // 5 juta
const double BASE_PRICE_PREMIUM_ECONOMY = 100000000; // 100 juta
const double BASE_PRICE_BUSINESS = 80000000; // 80 juta

// =====================
//  DATABASE BANDARA
// =====================

/// Pemetaan nama kota ke kode bandara
const Map<String, String> AIRPORT_CODES = {
  // Indonesia
  'Jakarta': 'CGK',
  'Surabaya': 'SUB',
  'Bandung': 'BDO',
  'Medan': 'KNO',
  'Makassar': 'UPG',
  'Denpasar': 'DPS',
  'Yogyakarta': 'YIA',
  'Banjarmasin': 'BDJ',
  'Palembang': 'PLM',
  'Manado': 'MDC',

  // Thailand
  'Bangkok': 'BKK',

  // Singapore
  'Singapore': 'SIN',

  // Malaysia
  'Kuala Lumpur': 'KUL',

  // Philippines
  'Manila': 'MNL',

  // Vietnam
  'Ho Chi Minh': 'SGN',
  'Hanoi': 'HAN',

  // Japan
  'Tokyo': 'NRT',
  'Osaka': 'KIX',
  'Fukuoka': 'FUK',

  // South Korea
  'Seoul': 'ICN',

  // Taiwan
  'Taipei': 'TPE',

  // China
  'Shanghai': 'PVG',
  'Beijing': 'PEI',
  'Hong Kong': 'HKG',

  // Australia
  'Sydney': 'SYD',
  'Melbourne': 'MEL',

  // USA
  'New York': 'JFK',
  'Los Angeles': 'LAX',
  'San Francisco': 'SFO',

  // Canada
  'Toronto': 'YYZ',

  // Brazil
  'Sao Paulo': 'GRU',
  'Rio de Janeiro': 'GIG',

  // Europe
  'London': 'LHR',
  'Paris': 'CDG',
  'Frankfurt': 'FRA',
  'Amsterdam': 'AMS',
  'Madrid': 'MAD',
  'Rome': 'FCO',
  'Barcelona': 'BCN',
  'Milan': 'MXP',
  'Munich': 'MUC',

  // Middle East
  'Dubai': 'DXB',
  'Abu Dhabi': 'AUH',
  'Doha': 'DOH',
  'Istanbul': 'IST',
};

/// Pemetaan kode bandara ke nama lengkap bandara
const Map<String, String> AIRPORT_NAMES = {
  // Indonesia
  'CGK': 'Bandara Internasional Soekarno-Hatta (Jakarta)',
  'SUB': 'Bandara Internasional Juanda (Surabaya)',
  'BDO': 'Bandara Internasional Husein Sastranegara (Bandung)',
  'KNO': 'Bandara Internasional Kualanamu (Medan)',
  'UPG': 'Bandara Internasional Sultan Hasanuddin (Makassar)',
  'DPS': 'Bandara Internasional Ngurah Rai (Denpasar, Bali)',
  'YIA': 'Bandara Internasional Yogyakarta',
  'BDJ': 'Bandara Internasional Syamsudin Noor (Banjarmasin)',
  'PLM': 'Bandara Internasional Sultan Mahmud Badaruddin II (Palembang)',
  'MDC': 'Bandara Internasional Sam Ratulangi (Manado)',

  // Thailand
  'BKK': 'Suvarnabhumi Airport (Bangkok)',

  // Singapore
  'SIN': 'Singapore Changi Airport',

  // Malaysia
  'KUL': 'Kuala Lumpur International Airport',

  // Philippines
  'MNL': 'Ninoy Aquino International Airport (Manila)',

  // Vietnam
  'SGN': 'Tan Son Nhat International Airport (Ho Chi Minh City)',
  'HAN': 'Noi Bai International Airport (Hanoi)',

  // Japan
  'NRT': 'Narita International Airport (Tokyo)',
  'KIX': 'Kansai International Airport (Osaka)',
  'FUK': 'Fukuoka Airport',

  // South Korea
  'ICN': 'Incheon International Airport (Seoul)',

  // Taiwan
  'TPE': 'Taiwan Taoyuan International Airport (Taipei)',

  // China
  'PVG': 'Shanghai Pudong International Airport',
  'PEI': 'Beijing Capital International Airport',
  'HKG': 'Hong Kong International Airport',

  // Australia
  'SYD': 'Sydney Kingsford Smith Airport',
  'MEL': 'Melbourne Airport',

  // USA
  'JFK': 'John F. Kennedy International Airport (New York)',
  'LAX': 'Los Angeles International Airport',
  'SFO': 'San Francisco International Airport',

  // Canada
  'YYZ': 'Toronto Pearson International Airport',

  // Brazil
  'GIG': 'Rio de Janeiro Galeão International Airport',
  'GRU': 'Sao Paulo Guarulhos International Airport',

  // Europe
  'LHR': 'London Heathrow Airport',
  'CDG': 'Paris Charles de Gaulle Airport',
  'FRA': 'Frankfurt am Main Airport',
  'AMS': 'Amsterdam Airport Schiphol',
  'MAD': 'Adolfo Suárez Madrid-Barajas Airport',
  'FCO': 'Rome Fiumicino Airport',
  'BCN': 'Barcelona-El Prat Airport',
  'MXP': 'Milan Malpensa Airport',
  'MUC': 'Munich Airport',

  // Middle East
  'DXB': 'Dubai International Airport',
  'AUH': 'Abu Dhabi International Airport',
  'DOH': 'Hamad International Airport (Doha)',
  'IST': 'Istanbul Airport',
};

// =====================
//  HELPER FUNCTIONS
// =====================

/// Mendapatkan nama bandara lengkap dari kode bandara
String getAirportName(String code) {
  return AIRPORT_NAMES[code] ?? code;
}

/// Mendapatkan kode bandara dari nama kota
String getAirportCode(String city) {
  return AIRPORT_CODES[city] ?? '';
}
