/// Constants dan Database
/// File ini berisi semua constants, airport database, dan harga dasar

// =====================
//  GLOBAL BASE PRICES
// =====================
const double BASE_PRICE_ECONOMY = 5000000; // 5 juta
const double BASE_PRICE_PREMIUM_ECONOMY = 100000000; // 100 juta
const double BASE_PRICE_BUSINESS = 80000000; // 80 juta

// =====================
//  AIRPORT DATABASE
// =====================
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
  'Bangkok': 'BKK',
  'Singapore': 'SIN',
  'Kuala Lumpur': 'KUL',
  'Manila': 'MNL',
  'Ho Chi Minh': 'SGN',
  'Hanoi': 'HAN',
  'Tokyo': 'NRT',
  'Osaka': 'KIX',
  'Fukuoka': 'FUK',
  'Seoul': 'ICN',
  'Taipei': 'TPE',
  'Shanghai': 'PVG',
  'Beijing': 'PEI',
  'Hong Kong': 'HKG',
  'Sydney': 'SYD',
  'Melbourne': 'MEL',
  'New York': 'JFK',
  'Los Angeles': 'LAX',
  'San Francisco': 'SFO',
  'Toronto': 'YYZ',
  'Sao Paulo': 'GIG',
  'Rio de Janeiro': 'GIG',
  'London': 'LHR',
  'Paris': 'CDG',
  'Frankfurt': 'FRA',
  'Amsterdam': 'AMS',
  'Madrid': 'MAD',
  'Rome': 'FCO',
  'Barcelona': 'BCN',
  'Milan': 'MXP',
  'Munich': 'MUC',
  'Dubai': 'DXB',
  'Abu Dhabi': 'AUH',
  'Doha': 'DOH',
  'Istanbul': 'IST',
};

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
  'BKK': 'Suvarnabhumi Airport (Bangkok)',
  'SIN': 'Singapore Changi Airport',
  'KUL': 'Kuala Lumpur International Airport',
  'MNL': 'Ninoy Aquino International Airport (Manila)',
  'SGN': 'Tan Son Nhat International Airport (Ho Chi Minh City)',
  'HAN': 'Noi Bai International Airport (Hanoi)',
  'NRT': 'Narita International Airport (Tokyo)',
  'KIX': 'Kansai International Airport (Osaka)',
  'FUK': 'Fukuoka Airport',
  'ICN': 'Incheon International Airport (Seoul)',
  'TPE': 'Taiwan Taoyuan International Airport (Taipei)',
  'PVG': 'Shanghai Pudong International Airport',
  'PEI': 'Beijing Capital International Airport',
  'HKG': 'Hong Kong International Airport',
  'SYD': 'Sydney Kingsford Smith Airport',
  'MEL': 'Melbourne Airport',
  'JFK': 'John F. Kennedy International Airport (New York)',
  'LAX': 'Los Angeles International Airport',
  'SFO': 'San Francisco International Airport',
  'YYZ': 'Toronto Pearson International Airport',
  'GIG': 'Rio de Janeiro Galeão International Airport',
  'GRU': 'Sao Paulo Guarulhos International Airport',
  'LHR': 'London Heathrow Airport',
  'CDG': 'Paris Charles de Gaulle Airport',
  'FRA': 'Frankfurt am Main Airport',
  'AMS': 'Amsterdam Airport Schiphol',
  'MAD': 'Adolfo Suárez Madrid-Barajas Airport',
  'FCO': 'Rome Fiumicino Airport',
  'BCN': 'Barcelona-El Prat Airport',
  'MXP': 'Milan Malpensa Airport',
  'MUC': 'Munich Airport',
  'DXB': 'Dubai International Airport',
  'AUH': 'Abu Dhabi International Airport',
  'DOH': 'Hamad International Airport (Doha)',
  'IST': 'Istanbul Airport',
};

/// Helper function untuk mendapatkan nama bandara lengkap
String getAirportName(String code) {
  return AIRPORT_NAMES[code] ?? code;
}

/// Helper function untuk mendapatkan kode bandara dari nama kota
String getAirportCode(String city) {
  return AIRPORT_CODES[city] ?? '';
}

// =====================
//  AIRLINE DATABASE
// =====================
const Map<String, String> AIRLINE_NAMES = {
  'GA': 'Garuda Indonesia',
  'BA': 'Batik Air',
  'LA': 'Lion Air',
  'SQ': 'Singapore Airlines',
  'CT': 'Citilink',
  'KL': 'KLM Royal Dutch Airlines',
  'UA': 'United Airlines',
  'AF': 'Air France',
  'AZ': 'Alitalia',
  'CX': 'Cathay Pacific',
  'LH': 'Lufthansa',
  'MS': 'EgyptAir',
  'EM': 'Emirates',
  'AA': 'Asiana Airlines',
};
