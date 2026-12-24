import '../models/models.dart';

/// Constants, harga dasar, dan promo Go Flight

// =====================
//  GLOBAL BASE PRICES (IDR)
// =====================
const double BASE_PRICE_ECONOMY = 2499000;
const double BASE_PRICE_PREMIUM_ECONOMY = 4299000;
const double BASE_PRICE_BUSINESS = 7899000;

// =====================
//  APP INFO
// =====================
const String APP_NAME = 'Go Flight';
const String APP_VERSION = '10.2.54';
const String COMPANY_NAME = 'PT. Maju Bersama';

// =====================
//  AIRPORT DATABASE MAPS
// =====================
const Map<String, String> AIRPORT_CODES = {
  'Indonesia': 'CGK',
  'Jakarta': 'CGK',
  'Bali': 'DPS',
  'Denpasar': 'DPS',
  'Surabaya': 'SUB',
  'Bandung': 'BDO',
  'Medan': 'KNO',
  'Makassar': 'UPG',
  'Yogyakarta': 'YIA',
  'Kalimantan': 'BPN',
  'Banjarmasin': 'BDJ',
  'Palembang': 'PLM',
  'Manado': 'MDC',
  'Jepang': 'NRT',
  'Tokyo': 'NRT',
  'Osaka': 'KIX',
  'Singapore': 'SIN',
  'Singapure': 'SIN',
  'Malaysia': 'KUL',
  'Kuala Lumpur': 'KUL',
  'Bangkok': 'BKK',
  'Seoul': 'ICN',
  'China': 'PVG',
  'Shanghai': 'PVG',
  'Arab Saudi': 'JED',
  'Dubai': 'DXB',
  'Belanda': 'AMS',
  'Amsterdam': 'AMS',
  'London': 'LHR',
  'Paris': 'CDG',
  'Brasil': 'GRU',
  'Brazil': 'GRU',
  'Sao Paulo': 'GRU',
  'New York': 'JFK',
};

const Map<String, String> AIRPORT_NAMES = {
  'CGK': 'Soekarno-Hatta International Airport (Jakarta)',
  'DPS': 'I Gusti Ngurah Rai International Airport (Bali)',
  'SUB': 'Juanda International Airport (Surabaya)',
  'BDO': 'Husein Sastranegara Airport (Bandung)',
  'KNO': 'Kualanamu International Airport (Medan)',
  'UPG': 'Sultan Hasanuddin International Airport (Makassar)',
  'YIA': 'Yogyakarta International Airport',
  'BPN': 'Sepinggan International Airport (Kalimantan)',
  'BDJ': 'Syamsudin Noor International Airport (Banjarmasin)',
  'PLM': 'Sultan Mahmud Badaruddin II Airport (Palembang)',
  'MDC': 'Sam Ratulangi International Airport (Manado)',
  'NRT': 'Narita International Airport (Tokyo)',
  'KIX': 'Kansai International Airport (Osaka)',
  'SIN': 'Singapore Changi Airport',
  'KUL': 'Kuala Lumpur International Airport',
  'BKK': 'Suvarnabhumi International Airport (Bangkok)',
  'ICN': 'Incheon International Airport (Seoul)',
  'PVG': 'Shanghai Pudong International Airport',
  'JED': 'King Abdulaziz International Airport (Jeddah)',
  'DXB': 'Dubai International Airport',
  'AMS': 'Amsterdam Airport Schiphol',
  'LHR': 'London Heathrow Airport',
  'CDG': 'Paris Charles de Gaulle Airport',
  'GRU': 'Sao Paulo Guarulhos International Airport',
  'JFK': 'John F. Kennedy International Airport (New York)',
};

String getAirportName(String code) => AIRPORT_NAMES[code] ?? code;

String getAirportCode(String city) => AIRPORT_CODES[city] ?? 'CGK';

// =====================
//  POPULAR PLACES
// =====================
const List<PopularPlace> POPULAR_PLACES = [
  PopularPlace(
    name: 'Gunung Fuji, Tokyo',
    city: 'Jepang',
    country: 'Jepang',
    imageAsset: 'assets/pop_fuji.png',
    startingPrice: 2499000,
    rating: 4.9,
    description:
        'Nikmati keindahan bunga sakura dan pemandangan Gunung Fuji yang ikonik sepanjang musim.',
  ),
  PopularPlace(
    name: 'Pantai Kuta & Ubud',
    city: 'Bali',
    country: 'Indonesia',
    imageAsset: 'assets/pop_bali.jpg',
    startingPrice: 1150000,
    rating: 4.8,
    description:
        'Pulau Dewata dengan pantai tropis eksotis, budaya kaya, dan kuliner kelas dunia.',
  ),
  PopularPlace(
    name: 'Marina Bay & Jewel',
    city: 'Singapore',
    country: 'Singapore',
    imageAsset: 'assets/pop_singapore.jpg',
    startingPrice: 1240000,
    rating: 4.8,
    description:
        'Kota futuristik dengan taman ikonik, pusat belanja modern, dan wisata keluarga terbaik.',
  ),
];

// =====================
//  PROMO VOUCHERS
// =====================
const List<PromoVoucher> AVAILABLE_PROMOS = [
  PromoVoucher(
    code: 'TRAVELSALE50',
    title: 'Travel Sale Diskon hingga 50%',
    description: 'Diskon spesial 20% + ekstra hingga Rp 600.000 bersama PT. Maju Bersama.',
    discountPercent: 20,
    maxDiscount: 600000,
    badge: 'TERLARIS',
  ),
  PromoVoucher(
    code: 'GOFLIGHTNEW',
    title: 'Promo Pengguna Baru',
    description: 'Potongan langsung 15% hingga Rp 450.000 untuk transaksi pertamamu.',
    discountPercent: 15,
    maxDiscount: 450000,
    badge: 'BARU',
  ),
  PromoVoucher(
    code: 'TPAYLATER10',
    title: 'Cashback TPayLater 10%',
    description: 'Bayar tiket pesawat nanti lebih hemat hingga Rp 350.000 dengan TPayLater.',
    discountPercent: 10,
    maxDiscount: 350000,
    badge: 'PAYLATER',
  ),
];
