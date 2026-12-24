import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const GoFlightApp());
}

/// =====================
///  ENUMS & MODELS
/// =====================

enum CabinClass { economy, firstClass, business }

enum PaymentMethod { visa, masterCard, atm, qris, eWallet, payLater }

enum FlightStatusType { idle, onTime, delayed, cancelled }

class User {
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String birthDate;
  final String nationality;
  final String role; // 'user' atau 'admin'

  const User({
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
    required this.birthDate,
    required this.nationality,
    this.role = 'user',
  });

  /// Check apakah user adalah admin
  bool get isAdmin => role == 'admin';

  /// Check apakah user adalah regular user
  bool get isRegularUser => role == 'user';
}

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
  'Jakarta': 'CGK', // Soekarno-Hatta International Airport
  'Surabaya': 'SUB', // Juanda International Airport
  'Bandung': 'BDO', // Husein Sastranegara International Airport
  'Medan': 'KNO', // Kualanamu International Airport
  'Makassar': 'UPG', // Sultan Hasanuddin International Airport
  'Denpasar': 'DPS', // Ngurah Rai International Airport (Bali)
  'Yogyakarta': 'YIA', // Yogyakarta International Airport
  'Banjarmasin': 'BDJ', // Syamsudin Noor International Airport
  'Palembang': 'PLM', // Sultan Mahmud Badaruddin II International Airport
  'Manado': 'MDC', // Sam Ratulangi International Airport

  // Thailand
  'Bangkok': 'BKK', // Suvarnabhumi Airport

  // Singapore
  'Singapore': 'SIN', // Singapore Changi Airport

  // Malaysia
  'Kuala Lumpur': 'KUL', // Kuala Lumpur International Airport

  // Philippines
  'Manila': 'MNL', // Ninoy Aquino International Airport

  // Vietnam
  'Ho Chi Minh': 'SGN', // Tan Son Nhat International Airport
  'Hanoi': 'HAN', // Noi Bai International Airport

  // Japan
  'Tokyo': 'NRT', // Narita International Airport
  'Osaka': 'KIX', // Kansai International Airport
  'Fukuoka': 'FUK', // Fukuoka Airport

  // South Korea
  'Seoul': 'ICN', // Incheon International Airport

  // Taiwan
  'Taipei': 'TPE', // Taiwan Taoyuan International Airport

  // China
  'Shanghai': 'PVG', // Shanghai Pudong International Airport
  'Beijing': 'PEI', // Beijing Capital International Airport
  'Hong Kong': 'HKG', // Hong Kong International Airport

  // Australia
  'Sydney': 'SYD', // Sydney Kingsford Smith Airport
  'Melbourne': 'MEL', // Melbourne Airport

  // USA
  'New York': 'JFK', // John F. Kennedy International Airport
  'Los Angeles': 'LAX', // Los Angeles International Airport
  'San Francisco': 'SFO', // San Francisco International Airport

  // Canada
  'Toronto': 'YYZ', // Toronto Pearson International Airport

  // Brazil
  'Sao Paulo':
      'GIG', // Rio de Janeiro Galeao International Airport (ou GRU for Sao Paulo)
  'Rio de Janeiro': 'GIG', // Rio de Janeiro Galeao International Airport

  // Europe
  'London': 'LHR', // London Heathrow Airport
  'Paris': 'CDG', // Paris Charles de Gaulle Airport
  'Frankfurt': 'FRA', // Frankfurt am Main Airport
  'Amsterdam': 'AMS', // Amsterdam Airport Schiphol
  'Madrid': 'MAD', // Adolfo Su rez Madrid-Barajas Airport
  'Rome': 'FCO', // Rome Fiumicino Airport
  'Barcelona': 'BCN', // Barcelona-El Prat Airport
  'Milan': 'MXP', // Milan Malpensa Airport
  'Munich': 'MUC', // Munich Airport

  // Middle East
  'Dubai': 'DXB', // Dubai International Airport
  'Abu Dhabi': 'AUH', // Abu Dhabi International Airport
  'Doha': 'DOH', // Hamad International Airport
  'Istanbul': 'IST', // Istanbul Airport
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
  'MAD': 'Adolfo Su rez Madrid-Barajas Airport',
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

// Helper function untuk mendapatkan nama bandara lengkap
String getAirportName(String code) {
  return AIRPORT_NAMES[code] ?? code;
}

// Helper function untuk mendapatkan kode bandara dari nama kota
String getAirportCode(String city) {
  return AIRPORT_CODES[city] ?? '';
}

class Flight {
  final String id;
  final String airline;
  final String from;
  final String to;
  final String fromAirport; // kode bandara asal
  final String toAirport; // kode bandara tujuan
  final DateTime departure;
  final DateTime arrival;
  final double price;
  final CabinClass cabinClass;
  final FlightStatusType status;
  final double? discountPercentage; // diskon dalam persen (misal: 20 untuk 20%)
  final bool isPromo; // flag apakah ini penerbangan promo

  Flight({
    required this.id,
    required this.airline,
    required this.from,
    required this.to,
    required this.fromAirport,
    required this.toAirport,
    required this.departure,
    required this.arrival,
    required this.price,
    required this.cabinClass,
    required this.status,
    this.discountPercentage,
    this.isPromo = false,
  });

  // Getter untuk harga setelah diskon
  double get discountedPrice {
    if (discountPercentage == null || discountPercentage == 0) {
      return price;
    }
    return price * (1 - (discountPercentage! / 100));
  }

  // Getter untuk nominal diskon
  double get discountAmount {
    if (discountPercentage == null) return 0;
    return price - discountedPrice;
  }

  // Getter untuk harga berdasarkan cabin class (menggunakan global base price)
  double getPriceForClass(CabinClass classType) {
    switch (classType) {
      case CabinClass.economy:
        return BASE_PRICE_ECONOMY;
      case CabinClass.firstClass:
        return BASE_PRICE_PREMIUM_ECONOMY;
      case CabinClass.business:
        return BASE_PRICE_BUSINESS;
    }
  }

  // Getter untuk harga setelah diskon berdasarkan cabin class
  double getDiscountedPriceForClass(CabinClass classType) {
    double basePrice = getPriceForClass(classType);
    if (discountPercentage == null || discountPercentage == 0) {
      return basePrice;
    }
    return basePrice * (1 - (discountPercentage! / 100));
  }
}

class Booking {
  final String id; // kode booking
  final Flight flight;
  final String passengerName;
  final String phone;
  final int passengers;
  final CabinClass cabinClass;
  final DateTime bookedAt;
  final PaymentMethod paymentMethod;
  final bool viaPayLater;
  final double totalPrice;
  double? rating; // rating 1-5
  String? reviewText; // review text

  Booking({
    required this.id,
    required this.flight,
    required this.passengerName,
    required this.phone,
    required this.passengers,
    required this.cabinClass,
    required this.bookedAt,
    required this.paymentMethod,
    required this.viaPayLater,
    required this.totalPrice,
    this.rating,
    this.reviewText,
  });
}

class PayLaterAccount {
  double limit;
  double used;
  PayLaterAccount({required this.limit, required this.used});
  double get available => limit - used;
}

class PopularPlace {
  final String name;
  final String country;
  final String imageAsset;
  const PopularPlace({
    required this.name,
    required this.country,
    required this.imageAsset,
  });
}

class SeatConfig {
  final int economy;
  final int premium;
  final int business;
  const SeatConfig({
    this.economy = 120,
    this.premium = 32,
    this.business = 12,
  });
}

class PaymentAccount {
  final String label; // mis: "BCA 1234"
  final String type; // mis: "Bank", "E-Wallet"
  const PaymentAccount({required this.label, required this.type});
}

class SearchResult {
  final List<Flight> flights;
  final String message; // info kenapa kosong / rekomendasi
  const SearchResult({required this.flights, required this.message});
}

/// =====================
///  DUMMY DATA
/// =====================

const List<PopularPlace> popularPlaces = [
  PopularPlace(
    name: 'Tokyo',
    country: 'Jepang',
    imageAsset: 'assets/pop_tokyo.jpg',
  ),
  PopularPlace(
    name: 'Bali',
    country: 'Indonesia',
    imageAsset: 'assets/pop_bali.jpg',
  ),
  PopularPlace(
    name: 'Singapore',
    country: 'Singapore',
    imageAsset: 'assets/pop_singapore.jpg',
  ),
];

/// =====================
///  APP STATE
/// =====================

class AppState extends ChangeNotifier {
  // device tracking
  String? connectedDeviceId = 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
  String connectedDeviceName = 'Android Device';
  String connectedDeviceType = 'Mobile';
  bool isLoggedIn = false;
  String? loginError;
  String userName = '';
  String userEmail = '';
  String userRole = 'user'; // 'user' atau 'admin'
  String? currentLoginProvider; // 'email', 'google', 'facebook'
  String? userProfilePhotoUrl; // untuk social login

  // foto profil (di produksi bisa jadi path foto dari HP)
  String? profilePhotoAsset;

  PayLaterAccount payLater = PayLaterAccount(limit: 5000000, used: 1500000);

  List<Flight> flights = [];
  List<Booking> bookings = [];
  List<PaymentAccount> paymentAccounts = [];

  // Registered users
  List<User> registeredUsers = [];

  // pengaturan akun
  String currency = 'Rupiah Indonesia';
  String language = 'Indonesia'; // Default bahasa Indonesia
  bool notificationEnabled = true;

  // konfigurasi kursi per pesawat
  final Map<String, SeatConfig> _seatConfig = {
    'GA001': const SeatConfig(economy: 150, premium: 40, business: 16),
    'BA002': const SeatConfig(economy: 140, premium: 32, business: 12),
    'LA003': const SeatConfig(economy: 180, premium: 36, business: 16),
    'GA010': const SeatConfig(economy: 120, premium: 24, business: 8),
    'CT011': const SeatConfig(economy: 160, premium: 28, business: 8),
    'BA012': const SeatConfig(economy: 130, premium: 24, business: 10),
  };

  // kursi yang sudah dibooking per flight & kelas
  final Map<String, Map<CabinClass, int>> _seatBooked = {};

  AppState() {
    _seedFlights();
    _seedTestUsers();
  }

  // =====================
  // Seed Test Users
  // =====================
  void _seedTestUsers() {
    // Admin user
    registeredUsers.add(
      const User(
        email: 'admin1458@gmail.com',
        password: 'admin123',
        fullName: 'Admin User',
        phone: '+6281234567890',
        birthDate: '1990-01-15',
        nationality: 'Indonesia',
        role: 'admin',
      ),
    );

    // Regular user 1
    registeredUsers.add(
      const User(
        email: 'user1@example.com',
        password: 'password1',
        fullName: 'John Traveler',
        phone: '+6281234567891',
        birthDate: '1995-05-20',
        nationality: 'Indonesia',
        role: 'user',
      ),
    );

    // Regular user 2
    registeredUsers.add(
      const User(
        email: 'user2@example.com',
        password: 'password2',
        fullName: 'Jane Wanderer',
        phone: '+6281234567892',
        birthDate: '1998-03-10',
        nationality: 'Indonesia',
        role: 'user',
      ),
    );
  }

  // Getter untuk status admin
  bool get isAdmin => userRole == 'admin';

  /// Check apakah user adalah regular user
  bool get isRegularUser => userRole == 'user';

  void setAdminStatus(bool value) {
    userRole = value ? 'admin' : 'user';
    notifyListeners();
  }

  void _seedFlights() {
    final now = DateTime.now();
    final baseDate = DateTime(now.year, now.month, now.day);

    flights = [
      // Jakarta (CGK) - Tokyo (NRT) - 3 different schedules
      Flight(
        id: 'GA001',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Tokyo',
        fromAirport: 'CGK',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(hours: 7)),
        arrival: baseDate.add(const Duration(hours: 16)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA002',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'Tokyo',
        fromAirport: 'CGK',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(hours: 10)),
        arrival: baseDate.add(const Duration(hours: 19, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.delayed,
      ),
      Flight(
        id: 'LA003',
        airline: 'Lion Air',
        from: 'Jakarta',
        to: 'Tokyo',
        fromAirport: 'CGK',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(hours: 13, minutes: 30)),
        arrival: baseDate.add(const Duration(hours: 22)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Jakarta (CGK) - Singapore (SIN) - 3 jadwal berbeda TANPA DUPLIKAT
      // Jadwal 1: Garuda 18:00 (IDLE) - Economy saja
      Flight(
        id: 'GA010',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 2, hours: 18)),
        arrival: baseDate.add(const Duration(days: 2, hours: 20)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      // Jadwal 2: Singapore Airlines 14:00 (ON TIME) - Economy saja
      Flight(
        id: 'SQ101',
        airline: 'Singapore Airlines',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 1, hours: 14)),
        arrival: baseDate.add(const Duration(days: 1, hours: 16)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Jadwal 3: Batik Air 20:00 (ON TIME) - Economy saja
      Flight(
        id: 'BA013',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 2, hours: 20)),
        arrival: baseDate.add(const Duration(days: 2, hours: 22)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // IDLE FLIGHTS DENGAN JADWAL BERBEDA
      // Idle 1: Jakarta - Surabaya (06:00) - PROMO 15%
      Flight(
        id: 'GA020',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Surabaya',
        fromAirport: 'CGK',
        toAirport: 'SUB',
        departure: baseDate.add(const Duration(hours: 6)),
        arrival: baseDate.add(const Duration(hours: 9)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 15,
        isPromo: true,
      ),
      // Idle 2: Jakarta - Bangkok (08:30) - PROMO 20%
      Flight(
        id: 'BA020',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'Bangkok',
        fromAirport: 'CGK',
        toAirport: 'BKK',
        departure: baseDate.add(const Duration(hours: 8, minutes: 30)),
        arrival: baseDate.add(const Duration(hours: 11)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 20,
        isPromo: true,
      ),
      // Idle 3: Jakarta - Medan (10:00)
      Flight(
        id: 'LA020',
        airline: 'Lion Air',
        from: 'Jakarta',
        to: 'Medan',
        fromAirport: 'CGK',
        toAirport: 'KNO',
        departure: baseDate.add(const Duration(hours: 10)),
        arrival: baseDate.add(const Duration(hours: 12, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      // Idle 4: Jakarta - Bali (12:00) - PROMO 25%
      Flight(
        id: 'SQ020',
        airline: 'Singapore Airlines',
        from: 'Jakarta',
        to: 'Bali',
        fromAirport: 'CGK',
        toAirport: 'DPS',
        departure: baseDate.add(const Duration(hours: 12)),
        arrival: baseDate.add(const Duration(hours: 14)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 25,
        isPromo: true,
      ),
      // Idle 5: Jakarta - Yogyakarta (15:00)
      Flight(
        id: 'CT020',
        airline: 'Citilink',
        from: 'Jakarta',
        to: 'Yogyakarta',
        fromAirport: 'CGK',
        toAirport: 'YIA',
        departure: baseDate.add(const Duration(hours: 15)),
        arrival: baseDate.add(const Duration(hours: 17)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      // Jakarta (CGK) - Kalimantan (BDJ) - 3 penerbangan x 3 kelas
      Flight(
        id: 'CT011',
        airline: 'Citilink',
        from: 'Jakarta',
        to: 'Banjarmasin',
        fromAirport: 'CGK',
        toAirport: 'BDJ',
        departure: baseDate.add(const Duration(days: 3, hours: 8)),
        arrival: baseDate.add(const Duration(days: 3, hours: 11)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA012',
        airline: 'Batik Air',
        from: 'Manado',
        to: 'Banjarmasin',
        fromAirport: 'MDC',
        toAirport: 'BDJ',
        departure: baseDate.add(const Duration(days: 5, hours: 10)),
        arrival: baseDate.add(const Duration(days: 5, hours: 13)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.delayed,
      ),
      // Jakarta (CGK) - Sao Paulo (GIG) - International Route
      Flight(
        id: 'GA002',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Sao Paulo',
        fromAirport: 'CGK',
        toAirport: 'GIG',
        departure: baseDate.add(const Duration(days: 1, hours: 22)),
        arrival: baseDate.add(const Duration(days: 2, hours: 14)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Jakarta (CGK) - New York (JFK) - International Route
      Flight(
        id: 'BA003',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'New York',
        fromAirport: 'CGK',
        toAirport: 'JFK',
        departure: baseDate.add(const Duration(days: 2, hours: 8)),
        arrival: baseDate.add(const Duration(days: 2, hours: 22)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Jakarta (CGK) - London (LHR) - International Route
      Flight(
        id: 'LA004',
        airline: 'Lion Air',
        from: 'Jakarta',
        to: 'London',
        fromAirport: 'CGK',
        toAirport: 'LHR',
        departure: baseDate.add(const Duration(days: 5, hours: 10)),
        arrival: baseDate.add(const Duration(days: 6, hours: 0)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      // Jakarta to Netherlands (Amsterdam)
      Flight(
        id: 'GA005',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Amsterdam',
        fromAirport: 'CGK',
        toAirport: 'AMS',
        departure: baseDate.add(const Duration(days: 2, hours: 10)),
        arrival: baseDate.add(const Duration(days: 3, hours: 8)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Amsterdam to Sao Paulo (Brazil)
      Flight(
        id: 'KL001',
        airline: 'KLM Royal Dutch Airlines',
        from: 'Amsterdam',
        to: 'Sao Paulo',
        fromAirport: 'AMS',
        toAirport: 'GIG',
        departure: baseDate.add(const Duration(days: 5, hours: 12)),
        arrival: baseDate.add(const Duration(days: 6, hours: 16)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Sao Paulo to New York
      Flight(
        id: 'UA001',
        airline: 'United Airlines',
        from: 'Sao Paulo',
        to: 'New York',
        fromAirport: 'GIG',
        toAirport: 'JFK',
        departure: baseDate.add(const Duration(days: 8, hours: 14)),
        arrival: baseDate.add(const Duration(days: 8, hours: 22)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // New York to London
      Flight(
        id: 'BA001',
        airline: 'British Airways',
        from: 'New York',
        to: 'London',
        fromAirport: 'JFK',
        toAirport: 'LHR',
        departure: baseDate.add(const Duration(days: 10, hours: 9)),
        arrival: baseDate.add(const Duration(days: 10, hours: 21)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // London to Paris
      Flight(
        id: 'AF001',
        airline: 'Air France',
        from: 'London',
        to: 'Paris',
        fromAirport: 'LHR',
        toAirport: 'CDG',
        departure: baseDate.add(const Duration(days: 12, hours: 8)),
        arrival: baseDate.add(const Duration(days: 12, hours: 10)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Paris to Rome
      Flight(
        id: 'AZ001',
        airline: 'Alitalia',
        from: 'Paris',
        to: 'Rome',
        fromAirport: 'CDG',
        toAirport: 'FCO',
        departure: baseDate.add(const Duration(days: 14, hours: 11)),
        arrival: baseDate.add(const Duration(days: 14, hours: 14)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Surabaya flights
      Flight(
        id: 'GA101',
        airline: 'Garuda Indonesia',
        from: 'Surabaya',
        to: 'Jakarta',
        fromAirport: 'SUB',
        toAirport: 'CGK',
        departure: baseDate.add(const Duration(hours: 6)),
        arrival: baseDate.add(const Duration(hours: 7, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Bangkok flights
      Flight(
        id: 'BA201',
        airline: 'Bangkok Airways',
        from: 'Bangkok',
        to: 'Tokyo',
        fromAirport: 'BKK',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(days: 1, hours: 11)),
        arrival: baseDate.add(const Duration(days: 1, hours: 19)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Dubai flights
      Flight(
        id: 'EM301',
        airline: 'Emirates',
        from: 'Dubai',
        to: 'London',
        fromAirport: 'DXB',
        toAirport: 'LHR',
        departure: baseDate.add(const Duration(days: 2, hours: 8)),
        arrival: baseDate.add(const Duration(days: 2, hours: 12)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // New York flights
      Flight(
        id: 'UA401',
        airline: 'United Airlines',
        from: 'New York',
        to: 'London',
        fromAirport: 'JFK',
        toAirport: 'LHR',
        departure: baseDate.add(const Duration(days: 1, hours: 9)),
        arrival: baseDate.add(const Duration(days: 1, hours: 21)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // London flights
      Flight(
        id: 'BA501',
        airline: 'British Airways',
        from: 'London',
        to: 'Berlin',
        fromAirport: 'LHR',
        toAirport: 'TXL',
        departure: baseDate.add(const Duration(hours: 11)),
        arrival: baseDate.add(const Duration(hours: 13, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA502',
        airline: 'British Airways',
        from: 'London',
        to: 'Madrid',
        fromAirport: 'LHR',
        toAirport: 'MAD',
        departure: baseDate.add(const Duration(days: 1, hours: 8)),
        arrival: baseDate.add(const Duration(days: 1, hours: 10, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Hong Kong flights
      Flight(
        id: 'CX601',
        airline: 'Cathay Pacific',
        from: 'Hong Kong',
        to: 'Singapore',
        fromAirport: 'HKG',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(hours: 10)),
        arrival: baseDate.add(const Duration(hours: 12, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'CX602',
        airline: 'Cathay Pacific',
        from: 'Hong Kong',
        to: 'Bangkok',
        fromAirport: 'HKG',
        toAirport: 'BKK',
        departure: baseDate.add(const Duration(hours: 14)),
        arrival: baseDate.add(const Duration(hours: 16)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Seoul flights
      Flight(
        id: 'AA701',
        airline: 'Asiana Airlines',
        from: 'Seoul',
        to: 'Tokyo',
        fromAirport: 'ICN',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(hours: 8)),
        arrival: baseDate.add(const Duration(hours: 10, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'AA702',
        airline: 'Asiana Airlines',
        from: 'Seoul',
        to: 'Hong Kong',
        fromAirport: 'ICN',
        toAirport: 'HKG',
        departure: baseDate.add(const Duration(days: 1, hours: 12)),
        arrival: baseDate.add(const Duration(days: 1, hours: 14, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Medan flights
      Flight(
        id: 'GA801',
        airline: 'Garuda Indonesia',
        from: 'Medan',
        to: 'Kuala Lumpur',
        fromAirport: 'KNO',
        toAirport: 'KUL',
        departure: baseDate.add(const Duration(hours: 11)),
        arrival: baseDate.add(const Duration(hours: 13)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA802',
        airline: 'Batik Air',
        from: 'Medan',
        to: 'Bangkok',
        fromAirport: 'KNO',
        toAirport: 'BKK',
        departure: baseDate.add(const Duration(hours: 9)),
        arrival: baseDate.add(const Duration(hours: 12)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Berlin flights
      Flight(
        id: 'LH901',
        airline: 'Lufthansa',
        from: 'Berlin',
        to: 'Paris',
        fromAirport: 'TXL',
        toAirport: 'CDG',
        departure: baseDate.add(const Duration(hours: 12)),
        arrival: baseDate.add(const Duration(hours: 13, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'LH902',
        airline: 'Lufthansa',
        from: 'Berlin',
        to: 'Rome',
        fromAirport: 'TXL',
        toAirport: 'FCO',
        departure: baseDate.add(const Duration(days: 2, hours: 10)),
        arrival: baseDate.add(const Duration(days: 2, hours: 13, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Cairo flights
      Flight(
        id: 'MS1001',
        airline: 'EgyptAir',
        from: 'Cairo',
        to: 'Dubai',
        fromAirport: 'CAI',
        toAirport: 'DXB',
        departure: baseDate.add(const Duration(hours: 15)),
        arrival: baseDate.add(const Duration(hours: 17, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'MS1002',
        airline: 'EgyptAir',
        from: 'Cairo',
        to: 'Istanbul',
        fromAirport: 'CAI',
        toAirport: 'IST',
        departure: baseDate.add(const Duration(days: 1, hours: 11)),
        arrival: baseDate.add(const Duration(days: 1, hours: 13, minutes: 30)),
        price: 5000000,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
    ];
    // Expand all economy flights with firstClass and business variants
    _expandFlightsWithCabinClasses();
  }

  void _expandFlightsWithCabinClasses() {
    final expandedFlights = <Flight>[];
    for (final flight in flights) {
      expandedFlights.add(flight);
      // Add firstClass variant (10 minutes later departure)
      expandedFlights.add(Flight(
        id: '${flight.id}-P',
        airline: flight.airline,
        from: flight.from,
        to: flight.to,
        fromAirport: flight.fromAirport,
        toAirport: flight.toAirport,
        departure: flight.departure.add(const Duration(minutes: 10)),
        arrival: flight.arrival,
        price: flight.price,
        cabinClass: CabinClass.firstClass,
        status: flight.status,
        discountPercentage: flight.discountPercentage,
        isPromo: flight.isPromo,
      ));
      // Add business variant (20 minutes later departure)
      expandedFlights.add(Flight(
        id: '${flight.id}-B',
        airline: flight.airline,
        from: flight.from,
        to: flight.to,
        fromAirport: flight.fromAirport,
        toAirport: flight.toAirport,
        departure: flight.departure.add(const Duration(minutes: 20)),
        arrival: flight.arrival,
        price: flight.price,
        cabinClass: CabinClass.business,
        status: flight.status,
        discountPercentage: flight.discountPercentage,
        isPromo: flight.isPromo,
      ));
    }
    flights = expandedFlights;
  }

  List<Flight> get idleFlights =>
      flights.where((f) => f.status == FlightStatusType.idle).toList();

  void loginWithEmail(String email, String password) {
    // Validasi format email
    if (!email.contains('@') || !email.contains('.')) {
      loginError = 'Format email tidak valid. Gunakan format: email@domain.com';
      notifyListeners();
      return;
    }

    final user = registeredUsers.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => const User(
        email: '',
        password: '',
        fullName: '',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      ),
    );

    if (user.email.isNotEmpty) {
      isLoggedIn = true;
      loginError = null;
      userName = user.fullName;
      userEmail = user.email;
      userRole = user.role;
    } else {
      // Cek apakah email ada tapi password salah
      final emailExists = registeredUsers.any((u) => u.email == email);
      if (emailExists) {
        loginError = 'Password tidak sesuai. Silakan coba lagi.';
      } else {
        loginError =
            'Email tidak terdaftar. Silakan buat akun terlebih dahulu.';
      }
    }
    notifyListeners();
  }

  void registerUser(User newUser) {
    final exists = registeredUsers.any((u) => u.email == newUser.email);
    if (exists) {
      loginError = 'Email sudah terdaftar';
    } else {
      registeredUsers.add(newUser);
      loginError = null;
      // Auto login setelah register
      isLoggedIn = true;
      userName = newUser.fullName;
      userEmail = newUser.email;
      userRole = newUser.role;
      currentLoginProvider = 'email';
    }
    notifyListeners();
  }

  void loginWithSocialProvider(User user, String provider, String? photoUrl) {
    final exists = registeredUsers.firstWhere(
      (u) => u.email == user.email,
      orElse: () => const User(
        email: '',
        password: '',
        fullName: '',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      ),
    );

    if (exists.email.isNotEmpty) {
      // User sudah terdaftar
      isLoggedIn = true;
      loginError = null;
      userName = exists.fullName;
      userEmail = exists.email;
      userRole = exists.role;
      currentLoginProvider = provider;
      userProfilePhotoUrl = photoUrl;
    } else {
      // User baru, auto register
      registeredUsers.add(user);
      isLoggedIn = true;
      loginError = null;
      userName = user.fullName;
      userEmail = user.email;
      userRole = user.role;
      currentLoginProvider = provider;
      userProfilePhotoUrl = photoUrl;
    }
    notifyListeners();
  }

  void loginWithGoogle() {
    // OAuth Login dengan Google
    // PRODUCTION IMPLEMENTATION NEEDED:
    // 1. Add package: google_sign_in: ^6.1.0 ke pubspec.yaml
    // 2. Setup Google Cloud Console credentials dan Firebase
    // 3. Konfigurasikan di android/build.gradle dan ios/Podfile
    // 4. Implementasi real OAuth:
    //
    // final GoogleSignIn _googleSignIn = GoogleSignIn();
    // try {
    //   final user = await _googleSignIn.signIn();
    //   if (user != null) {
    //     final email = user.email;
    //     final name = user.displayName ?? 'Google User';
    //     // Check if user exists and login or create
    //     final exists = registeredUsers.firstWhere(
    //       (u) => u.email == email,
    //       orElse: () => const User(...),
    //     );
    //     ... authenticate user
    //   }
    // } catch (error) {
    //   loginError = 'Google sign-in failed: $error';
    // }

    // CURRENT: Demo/Simulation mode
    const email = 'googleuser@gmail.com';
    final exists = registeredUsers.firstWhere(
      (u) => u.email == email,
      orElse: () => const User(
        email: '',
        password: '',
        fullName: '',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      ),
    );

    if (exists.email.isNotEmpty) {
      isLoggedIn = true;
      loginError = null;
      userName = exists.fullName;
      userEmail = exists.email;
      userRole = exists.role;
    } else {
      final newUser = const User(
        email: email,
        password: 'google_oauth',
        fullName: 'Google User',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      );
      registeredUsers.add(newUser);
      isLoggedIn = true;
      loginError = null;
      userName = newUser.fullName;
      userEmail = newUser.email;
      userRole = newUser.role;
    }
    notifyListeners();
  }

  void loginWithFacebook() {
    // OAuth Login dengan Facebook
    // PRODUCTION IMPLEMENTATION NEEDED:
    // 1. Add package: flutter_facebook_sdk: ^5.0.0+ atau firebase_auth ke pubspec.yaml
    // 2. Setup Facebook App ID di Facebook Developer Console
    // 3. Konfigurasikan android/app/src/main/AndroidManifest.xml dan Info.plist iOS
    // 4. Implementasi real OAuth:
    //
    // import 'package:flutter_facebook_sdk/flutter_facebook_sdk.dart';
    //
    // try {
    //   final result = await FacebookAuth.instance.login(
    //     permissions: ['email', 'public_profile'],
    //   );
    //
    //   if (result.status == LoginStatus.success) {
    //     final userData = await FacebookAuth.instance.getUserData(
    //       fields: 'email,name,picture',
    //     );
    //     final email = userData['email'];
    //     final name = userData['name'];
    //     // Check if user exists and login or create
    //     ... authenticate user
    //   }
    // } catch (error) {
    //   loginError = 'Facebook login failed: $error';
    // }

    // CURRENT: Demo/Simulation mode
    const email = 'facebookuser@facebook.com';
    final exists = registeredUsers.firstWhere(
      (u) => u.email == email,
      orElse: () => const User(
        email: '',
        password: '',
        fullName: '',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      ),
    );

    if (exists.email.isNotEmpty) {
      isLoggedIn = true;
      loginError = null;
      userName = exists.fullName;
      userEmail = exists.email;
      userRole = exists.role;
    } else {
      final newUser = const User(
        email: email,
        password: 'facebook_oauth',
        fullName: 'Facebook User',
        phone: '',
        birthDate: '',
        nationality: '',
        role: 'user',
      );
      registeredUsers.add(newUser);
      isLoggedIn = true;
      loginError = null;
      userName = newUser.fullName;
      userEmail = newUser.email;
      userRole = newUser.role;
    }
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    userRole = 'user'; // Reset role to default
    // Clear device tracking on logout
    connectedDeviceId = null;
    connectedDeviceName = '';
    connectedDeviceType = '';
    bookings.clear();
    notifyListeners();
  }

  void updateProfile({required String name, required String email}) {
    userName = name;
    userEmail = email;
    notifyListeners();
  }

  void setProfilePhotoAsset(String assetPath) {
    profilePhotoAsset = assetPath;
    notifyListeners();
  }

  void addPaymentAccount(PaymentAccount acc) {
    paymentAccounts.add(acc);
    notifyListeners();
  }

  void toggleProfilePrivate(bool value) {
    // Feature removed
  }

  void setCurrency(String value) {
    currency = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void toggleNotification(bool value) {
    notificationEnabled = value;
    notifyListeners();
  }

  int seatsAvailable(Flight f, CabinClass cabin) {
    final cfg = _seatConfig[f.id] ?? const SeatConfig();
    final bookedForFlight = _seatBooked[f.id] ?? {};
    final booked = bookedForFlight[cabin] ?? 0;

    int capacity;
    switch (cabin) {
      case CabinClass.economy:
        capacity = cfg.economy;
        break;
      case CabinClass.firstClass:
        capacity = cfg.premium;
        break;
      case CabinClass.business:
        capacity = cfg.business;
        break;
    }
    return capacity - booked;
  }

  Booking? createBooking({
    required Flight flight,
    required String name,
    required String phone,
    required int passengers,
    required CabinClass cabinClass,
    required PaymentMethod method,
    required bool viaPayLater,
  }) {
    // cek kursi cukup?
    final available = seatsAvailable(flight, cabinClass);
    if (available < passengers) {
      return null;
    }

    // Hitung harga berdasarkan cabin class
    double basePricePerPassenger = flight.getPriceForClass(cabinClass);
    double pricePerPassenger = basePricePerPassenger;
    if (flight.isPromo && flight.discountPercentage != null) {
      pricePerPassenger =
          basePricePerPassenger * (1 - (flight.discountPercentage! / 100));
    }
    final totalPrice = pricePerPassenger * passengers;

    if (viaPayLater) {
      if (payLater.available < totalPrice) {
        return null;
      }
      payLater.used += totalPrice;
    }

    final code =
        'GF-${flight.id}-${DateTime.now().millisecondsSinceEpoch % 100000}';

    // update kursi terpakai
    final bookedMap = _seatBooked[flight.id] ?? {};
    bookedMap[cabinClass] = (bookedMap[cabinClass] ?? 0) + passengers;
    _seatBooked[flight.id] = bookedMap;

    final booking = Booking(
      id: code,
      flight: flight,
      passengerName: name,
      phone: phone,
      passengers: passengers,
      cabinClass: cabinClass,
      bookedAt: DateTime.now(),
      paymentMethod: method,
      viaPayLater: viaPayLater,
      totalPrice: totalPrice,
    );
    bookings.add(booking);
    notifyListeners();
    return booking;
  }

  List<Booking> get activeBookings => bookings
      .where((b) => b.flight.departure.isAfter(DateTime.now()))
      .toList();

  List<Booking> get completedBookings => bookings
      .where((b) => b.flight.departure.isBefore(DateTime.now()))
      .toList();

  List<Booking> get payLaterBookings =>
      bookings.where((b) => b.viaPayLater).toList();

  void cancelBooking(String bookingId) {
    final idx = bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final booking = bookings[idx];
      // Refund kursi
      final bookedMap = _seatBooked[booking.flight.id] ?? {};
      bookedMap[booking.cabinClass] =
          (bookedMap[booking.cabinClass] ?? 0) - booking.passengers;
      _seatBooked[booking.flight.id] = bookedMap;

      // Refund TPayLater jika ada
      if (booking.viaPayLater) {
        payLater.used -= booking.totalPrice;
      }

      // Hapus booking
      bookings.removeAt(idx);
      notifyListeners();
    }
  }

  SearchResult searchFlights({
    required String from,
    required String to,
    required DateTime date,
    required CabinClass cabinClass,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final searchDay = DateTime(date.year, date.month, date.day);

    // tanggal di masa lalu
    if (searchDay.isBefore(today)) {
      return const SearchResult(
        flights: [],
        message:
            'Tanggal yang dipilih sudah lewat.\nSilakan pilih tanggal hari ini atau setelahnya.',
      );
    }

    // terlalu jauh ke depan (> 6 bulan)
    final sixMonthsLater = DateTime(today.year, today.month + 6, today.day);
    if (searchDay.isAfter(sixMonthsLater)) {
      return const SearchResult(
        flights: [],
        message:
            'Jadwal penerbangan untuk tanggal ini belum tersedia.\nPilih tanggal maksimal 6 bulan dari hari ini.',
      );
    }

    // filter penerbangan di tanggal tersebut
    List<Flight> sameDayFlights = flights.where((f) {
      final fd = DateTime(f.departure.year, f.departure.month, f.departure.day);
      final sameDay = fd == searchDay;
      return f.from.toLowerCase() == from.toLowerCase() &&
          f.to.toLowerCase() == to.toLowerCase() &&
          sameDay &&
          f.cabinClass == cabinClass;
    }).toList();

    if (sameDayFlights.isNotEmpty) {
      return SearchResult(flights: sameDayFlights, message: '');
    }

    // kalau kosong ? cari H-1 & H+1
    final prevDay = searchDay.subtract(const Duration(days: 1));
    final nextDay = searchDay.add(const Duration(days: 1));

    List<Flight> alt = flights.where((f) {
      final fd = DateTime(f.departure.year, f.departure.month, f.departure.day);
      final okPrev = fd == prevDay;
      final okNext = fd == nextDay;
      return f.from.toLowerCase() == from.toLowerCase() &&
          f.to.toLowerCase() == to.toLowerCase() &&
          (okPrev || okNext) &&
          f.cabinClass == cabinClass;
    }).toList();

    if (alt.isNotEmpty) {
      return SearchResult(
        flights: alt,
        message:
            'Tidak ada penerbangan pada tanggal yang kamu pilih.\nBerikut penerbangan terdekat di sekitar tanggal tersebut:',
      );
    }

    return const SearchResult(
      flights: [],
      message:
          'Tidak ada penerbangan untuk rute dan tanggal ini.\nCoba ubah rute atau tanggal keberangkatan.',
    );
  }

  List<Flight> searchStatus({
    required String from,
    required String to,
    required DateTime date,
  }) {
    return flights.where((f) {
      final sameDay = f.departure.year == date.year &&
          f.departure.month == date.month &&
          f.departure.day == date.day;
      return f.from.toLowerCase() == from.toLowerCase() &&
          f.to.toLowerCase() == to.toLowerCase() &&
          sameDay;
    }).toList();
  }
}

/// =====================
///  APP STATE SCOPE
/// =====================

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required Widget child,
  }) : super(notifier: notifier, child: child);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}

/// =====================
///  ROOT APP
/// =====================

class GoFlightApp extends StatefulWidget {
  const GoFlightApp({super.key});
  @override
  State<GoFlightApp> createState() => _GoFlightAppState();
}

class _GoFlightAppState extends State<GoFlightApp> {
  final AppState _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          // Convert language name to Locale
          Locale getLocaleFromLanguage(String language) {
            switch (language.toLowerCase()) {
              case 'english':
                return const Locale('en');
              case 'indonesia':
                return const Locale('id');
              default:
                return const Locale('id');
            }
          }

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Go Flight',
            theme: ThemeData(
              primaryColor: const Color(0xFF2962FF),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2962FF),
              ),
              useMaterial3: true,
            ),
            locale: getLocaleFromLanguage(_state.language),
            home: _getHomePage(_state),
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('id'),
              Locale('ja'),
            ],
          );
        },
      ),
    );
  }

  /// =====================
  /// Helper Methods untuk Filtering Admin & User
  /// =====================

  /// Routing berdasarkan role user (Admin vs Regular User)
  Widget _getHomePage(AppState state) {
    // Jika belum login, tampilkan halaman login
    if (!state.isLoggedIn) {
      return const LoginPage();
    }

    // Jika sudah login, cek apakah admin atau regular user
    if (state.isAdmin) {
      // Admin user -> admin dashboard (akan dibuat)
      return const AdminDashboardPage();
    } else {
      // Regular user -> main flight booking interface
      return const MainShell();
    }
  }
}

/// =====================
///  PLACEHOLDER ADMIN DASHBOARD
/// =====================
/// TODO: Ganti dengan admin_dashboard.dart ketika sudah ada

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});
  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: theme.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang, Admin!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appState.userName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Statistics Cards
            const Text(
              'Statistik Sistem',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              children: [
                _buildStatCard(
                  context,
                  'Total Users',
                  '${appState.registeredUsers.length}',
                  Icons.people,
                  Colors.blue,
                ),
                _buildStatCard(
                  context,
                  'Total Flights',
                  '${appState.flights.length}',
                  Icons.flight_takeoff,
                  Colors.orange,
                ),
                _buildStatCard(
                  context,
                  'Total Bookings',
                  '${appState.bookings.length}',
                  Icons.book_online,
                  Colors.green,
                ),
                _buildStatCard(
                  context,
                  'Total Payments',
                  '${appState.paymentAccounts.length}',
                  Icons.payment,
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Admin Menu
            const Text(
              'Menu Admin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuButton(
              context,
              'Manajemen Users',
              Icons.people_outline,
              Colors.blue,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminUsersManagementPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _buildMenuButton(
              context,
              'Manajemen Flights',
              Icons.flight_takeoff_outlined,
              Colors.orange,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminFlightsManagementPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _buildMenuButton(
              context,
              'Manajemen Bookings',
              Icons.book_online_outlined,
              Colors.green,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminBookingsManagementPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _buildMenuButton(
              context,
              'Laporan Payments',
              Icons.payment_outlined,
              Colors.purple,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminPaymentsReportPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _buildMenuButton(
              context,
              'Pengaturan Sistem',
              Icons.settings_outlined,
              Colors.teal,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminSystemSettingsPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  appState.logout();
                  Navigator.of(context).pushReplacementNamed('/');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper widget untuk stat card
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Helper widget untuk menu button
  Widget _buildMenuButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// =====================
///  ADMIN - USERS MANAGEMENT PAGE
/// =====================
class AdminUsersManagementPage extends StatefulWidget {
  const AdminUsersManagementPage({super.key});
  @override
  State<AdminUsersManagementPage> createState() =>
      _AdminUsersManagementPageState();
}

class _AdminUsersManagementPageState extends State<AdminUsersManagementPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Users'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appState.registeredUsers.length,
        itemBuilder: (context, index) {
          final user = appState.registeredUsers[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(user.fullName[0]),
              ),
              title: Text(user.fullName),
              subtitle: Text(user.email),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: user.role == 'admin' ? Colors.red : Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  user.role.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// =====================
///  ADMIN - FLIGHTS MANAGEMENT PAGE
/// =====================
class AdminFlightsManagementPage extends StatefulWidget {
  const AdminFlightsManagementPage({super.key});
  @override
  State<AdminFlightsManagementPage> createState() =>
      _AdminFlightsManagementPageState();
}

class _AdminFlightsManagementPageState
    extends State<AdminFlightsManagementPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Flights'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appState.flights.length,
        itemBuilder: (context, index) {
          final flight = appState.flights[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text('${flight.from} → ${flight.to}'),
              subtitle: Text('Pesawat: ${flight.airline}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp${flight.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${flight.airline}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// =====================
///  ADMIN - BOOKINGS MANAGEMENT PAGE
/// =====================
class AdminBookingsManagementPage extends StatefulWidget {
  const AdminBookingsManagementPage({super.key});
  @override
  State<AdminBookingsManagementPage> createState() =>
      _AdminBookingsManagementPageState();
}

class _AdminBookingsManagementPageState
    extends State<AdminBookingsManagementPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Bookings'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appState.bookings.length,
        itemBuilder: (context, index) {
          final booking = appState.bookings[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text('Booking ID: ${booking.id}'),
              subtitle: Text(
                'Penumpang: ${booking.passengerName}\nTanggal: ${booking.bookedAt.toString().split(' ')[0]}',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Confirmed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// =====================
///  ADMIN - PAYMENTS REPORT PAGE
/// =====================
class AdminPaymentsReportPage extends StatefulWidget {
  const AdminPaymentsReportPage({super.key});
  @override
  State<AdminPaymentsReportPage> createState() =>
      _AdminPaymentsReportPageState();
}

class _AdminPaymentsReportPageState extends State<AdminPaymentsReportPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    // Calculate total revenue
    double totalRevenue = appState.bookings.fold(0, (sum, booking) {
      return sum + booking.totalPrice;
    });

    // Count payments by method
    Map<String, int> paymentCounts = {};
    for (var booking in appState.bookings) {
      final method = booking.paymentMethod.toString().split('.').last;
      paymentCounts[method] = (paymentCounts[method] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Payments'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Revenue Card
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Revenue',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rp${totalRevenue.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method Distribution
            const Text(
              'Distribusi Metode Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...paymentCounts.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(entry.key),
                  trailing: Text(
                    '${entry.value} transaksi',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  ADMIN - SYSTEM SETTINGS PAGE
/// =====================
class AdminSystemSettingsPage extends StatefulWidget {
  const AdminSystemSettingsPage({super.key});
  @override
  State<AdminSystemSettingsPage> createState() =>
      _AdminSystemSettingsPageState();
}

class _AdminSystemSettingsPageState extends State<AdminSystemSettingsPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Sistem'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            title: Text('Sistem'),
            tileColor: Colors.black12,
          ),
          Card(
            child: ListTile(
              title: const Text('Bahasa Aplikasi'),
              subtitle: Text(appState.language),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Mata Uang Default'),
              subtitle: Text(appState.currency),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 16),
          const ListTile(
            title: Text('Keamanan'),
            tileColor: Colors.black12,
          ),
          Card(
            child: ListTile(
              title: const Text('Versi Aplikasi'),
              subtitle: const Text('1.0.0'),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Total Users'),
              subtitle: Text('${appState.registeredUsers.length} pengguna'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Total Flights'),
              subtitle: Text('${appState.flights.length} penerbangan'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Total Bookings'),
              subtitle: Text('${appState.bookings.length} pemesanan'),
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  LOGIN
/// =====================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.primaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white24,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Go Flight',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Temukan tiket terbaik\nuntuk perjalananmu',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 20,
                        color: Colors.black12,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (appState.loginError != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  appState.loginError!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.email_outlined),
                          hintText: 'Masukkan email kamu',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline),
                          hintText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            appState.loginWithEmail(
                              _emailController.text.trim(),
                              _passwordController.text.trim(),
                            );
                          },
                          child: const Text('Login'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text(
                          'Lupa Password?',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text(
                          'Belum punya akun? Daftar di sini',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('atau login dengan'),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => appState.loginWithGoogle(),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.transparent,
                              child: Image.asset(
                                'assets/google.png',
                                width: 32,
                                height: 32,
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          GestureDetector(
                            onTap: () => appState.loginWithFacebook(),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.transparent,
                              child: Image.asset(
                                'assets/facebook.png',
                                width: 32,
                                height: 32,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// =====================
///  REGISTER PAGE
/// =====================

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _nationalityController = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;

  String? _validateEmail(String value) {
    if (value.isEmpty) return 'Email tidak boleh kosong';
    if (!value.contains('@')) return 'Format email tidak valid';
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return 'Password tidak boleh kosong';
    if (value.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  String? _validateName(String value) {
    if (value.isEmpty) return 'Nama tidak boleh kosong';
    if (value.length < 3) return 'Nama minimal 3 karakter';
    return null;
  }

  String? _validatePhone(String value) {
    if (value.isEmpty) return 'Nomor telepon tidak boleh kosong';
    if (!value.startsWith('+') && !value.startsWith('0')) {
      return 'Nomor telepon harus dimulai dengan + atau 0';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun Baru'),
        backgroundColor: theme.primaryColor,
      ),
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                'Buat Akun Go Flight',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Isi formulir di bawah untuk membuat akun baru',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 10,
                      color: Colors.black.withValues(alpha: 0.08),
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (appState.loginError != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.red),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                appState.loginError!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Text(
                      'Nama Lengkap',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _fullNameController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama lengkap',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Email',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        hintText: 'example@email.com',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Password',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() => _obscure = !_obscure);
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Konfirmasi Password',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        hintText: 'Masukkan ulang password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() => _obscureConfirm = !_obscureConfirm);
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Nomor Telepon',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        hintText: '+6281234567890 atau 08xx',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Tanggal Lahir',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _birthDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Pilih tanggal lahir',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
                          firstDate: DateTime(1960),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          _birthDateController.text =
                              '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kewarganegaraan',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nationalityController,
                      decoration: InputDecoration(
                        hintText: 'Contoh: Indonesia, Malaysia, dll',
                        prefixIcon: const Icon(Icons.public_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          // Validate
                          final nameError =
                              _validateName(_fullNameController.text.trim());
                          final emailError =
                              _validateEmail(_emailController.text.trim());
                          final passwordError = _validatePassword(
                              _passwordController.text.trim());
                          final phoneError =
                              _validatePhone(_phoneController.text.trim());

                          if (nameError != null ||
                              emailError != null ||
                              passwordError != null ||
                              phoneError != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(nameError ??
                                    emailError ??
                                    passwordError ??
                                    phoneError ??
                                    'Error'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (_passwordController.text !=
                              _confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Password tidak sesuai dengan konfirmasi'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (_birthDateController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Tanggal lahir tidak boleh kosong'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (_nationalityController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Kewarganegaraan tidak boleh kosong'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // Register
                          final newUser = User(
                            email: _emailController.text.trim(),
                            password: _passwordController.text.trim(),
                            fullName: _fullNameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            birthDate: _birthDateController.text.trim(),
                            nationality: _nationalityController.text.trim(),
                          );

                          appState.registerUser(newUser);

                          if (appState.isLoggedIn) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Pendaftaran berhasil! Selamat datang!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun? '),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Login di sini',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }
}

/// =====================
///  MAIN SHELL + NAV
/// =====================

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _showBottomNav = true;

  final _pages = const [
    HomePage(),
    SearchPage(),
    MyTripsPage(),
    MenuPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.direction == AxisDirection.down) {
            if (!_showBottomNav) {
              setState(() => _showBottomNav = true);
            }
          } else if (notification.direction == AxisDirection.up) {
            if (_showBottomNav) {
              setState(() => _showBottomNav = false);
            }
          }
          return true;
        },
        child: _pages[_index],
      ),
      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.translationValues(0, _showBottomNav ? 0 : 100, 0),
        child: BottomNavigationBar(
          currentIndex: _index,
          selectedItemColor: theme.primaryColor,
          unselectedItemColor: Colors.grey[600],
          backgroundColor: _showBottomNav ? Colors.white : Colors.grey[300],
          elevation: _showBottomNav ? 8 : 2,
          type: BottomNavigationBarType.fixed,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.navigation_rounded),
              label: 'Flight',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.card_travel),
              label: 'My Trips',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.tune),
              label: 'Menu',
            ),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  REAL-TIME CLOCK
/// =====================

class RealTimeClock extends StatelessWidget {
  const RealTimeClock({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DateTime>(
      stream: Stream.periodic(
        const Duration(seconds: 1),
        (_) => DateTime.now(),
      ),
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        final time =
            '${_two(now.hour)}:${_two(now.minute)}:${_two(now.second)}';
        return Text(
          time,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        );
      },
    );
  }
}

/// =====================
///  PROMO LIST PAGE
/// =====================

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

class PromoListPage extends StatelessWidget {
  const PromoListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    // Filter flights dengan isPromo = true
    final promoFlights = appState.flights
        .where((f) => f.isPromo && f.discountPercentage != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Promo Flights'),
        elevation: 0,
      ),
      body: promoFlights.isEmpty
          ? Center(
              child: Text(
                'No promo flights available',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade600, Colors.red.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TRAVEL SALE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'DISKON HINGGA 50%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${promoFlights.length} penerbangan promo tersedia',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                for (final flight in promoFlights) ...[
                  _PromoFlightCard(flight: flight),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class _PromoFlightCard extends StatelessWidget {
  final Flight flight;

  const _PromoFlightCard({required this.flight});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final discountPercent =
        flight.discountPercentage?.toStringAsFixed(0) ?? '0';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // Header dengan discount badge
          Container(
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      flight.airline,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      flight.id,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'DISKON $discountPercent%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Flight details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          flight.departure
                              .toString()
                              .split(' ')[1]
                              .substring(0, 5),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          flight.from,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(Icons.flight_takeoff, size: 20),
                          const SizedBox(height: 4),
                          Text(
                            '${(flight.arrival.difference(flight.departure).inMinutes / 60).toStringAsFixed(1)}h',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          flight.arrival
                              .toString()
                              .split(' ')[1]
                              .substring(0, 5),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          flight.to,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Harga per penumpang',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatCurrency(flight.discountedPrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _formatCurrency(flight.price),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingFormPage(
                            flight: flight,
                            passengers: 1,
                            cabinClass: CabinClass.economy,
                          ),
                        ),
                      );
                    },
                    child: const Text('Pesan Sekarang'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  HOME + POPUP PROMO + IDLE FLIGHTS
/// =====================

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _promoShown = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final idleFlights = appState.idleFlights;

    if (!_promoShown && appState.notificationEnabled) {
      _promoShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Travel Sale!'),
            content: const Text(
              'Diskon hingga 50% + ekstra hingga Rp 600.000\n'
              'untuk destinasi favoritmu bersama PT. Maju Bersama.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Nanti Saja'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Arahkan ke PromoListPage untuk menampilkan tiket promo
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PromoListPage()),
                  );
                },
                child: const Text('Ambil Promo'),
              ),
            ],
          ),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 4,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
              width: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Go Flight',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                RealTimeClock(),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Where you want to go?',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            readOnly: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HomeShortcut(
                icon: Icons.flight_takeoff,
                label: 'Flight',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchPage()),
                  );
                },
              ),
              _HomeShortcut(
                icon: Icons.card_travel,
                label: 'My Trips',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyTripsPage()),
                  );
                },
              ),
              _HomeShortcut(
                icon: Icons.access_time,
                label: 'Flight Status',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FlightStatusPage(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: const DecorationImage(
                image: AssetImage('assets/promo_banner.png'),
                fit: BoxFit.cover,
              ),
            ),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '',
                      style: TextStyle(
                        color: Color.fromARGB(0, 255, 255, 255),
                        fontSize: 12,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PromoListPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        'Book Now',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Popular places',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PopularPlacesPage(),
                    ),
                  );
                },
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: popularPlaces.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final place = popularPlaces[index];
                return _PopularPlaceCard(place: place);
              },
            ),
          ),
          const SizedBox(height: 24),
          if (idleFlights.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Idle flights siap berangkat',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const IdleFlightsListPage(),
                      ),
                    );
                  },
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final f in idleFlights.take(2))
              _IdleFlightCard(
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
              ),
            const SizedBox(height: 16),
          ],
          Text(
            'Hi, ${appState.userName}. Siap liburan? ✈️',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _HomeShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _HomeShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                color: Colors.black12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: theme.primaryColor),
              const SizedBox(height: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopularPlaceCard extends StatelessWidget {
  final PopularPlace place;
  const _PopularPlaceCard({required this.place});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              place.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey),
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      place.country,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// Card flight idle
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
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  Icon(Icons.flight_takeoff, color: Colors.blue[400], size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flight.airline,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${flight.fromAirport} (${flight.from}) → ${flight.toAirport} (${flight.to})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _formatTime(flight.departure),
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'IDLE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      if (flight.isPromo)
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'DISKON ${flight.discountPercentage?.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (flight.isPromo)
                    Row(
                      children: [
                        Text(
                          _formatCurrency(flight.price),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatCurrency(flight.discountedPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      _formatCurrency(flight.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                _showClassSelectionSheet(context);
              },
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: const Text('Pesan', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _showClassSelectionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Kelas Penerbangan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _ClassPromoCard(
                className: 'Ekonomi',
                price: flight.isPromo && flight.discountPercentage != null
                    ? flight.getDiscountedPriceForClass(CabinClass.economy)
                    : flight.getPriceForClass(CabinClass.economy),
                discount:
                    (flight.discountPercentage?.toStringAsFixed(0) ?? '0') +
                        '%',
                originalPrice:
                    flight.isPromo && flight.discountPercentage != null
                        ? flight.getPriceForClass(CabinClass.economy)
                        : null,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BookingFormPage(
                        flight: flight,
                        passengers: 1,
                        cabinClass: CabinClass.economy,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ClassPromoCard(
                className: 'First Class',
                price: flight.isPromo && flight.discountPercentage != null
                    ? flight.getDiscountedPriceForClass(CabinClass.firstClass)
                    : flight.getPriceForClass(CabinClass.firstClass),
                discount:
                    (flight.discountPercentage?.toStringAsFixed(0) ?? '0') +
                        '%',
                originalPrice:
                    flight.isPromo && flight.discountPercentage != null
                        ? flight.getPriceForClass(CabinClass.firstClass)
                        : null,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BookingFormPage(
                        flight: flight,
                        passengers: 1,
                        cabinClass: CabinClass.firstClass,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ClassPromoCard(
                className: 'Business',
                price: flight.isPromo && flight.discountPercentage != null
                    ? flight.getDiscountedPriceForClass(CabinClass.business)
                    : flight.getPriceForClass(CabinClass.business),
                discount:
                    (flight.discountPercentage?.toStringAsFixed(0) ?? '0') +
                        '%',
                originalPrice:
                    flight.isPromo && flight.discountPercentage != null
                        ? flight.getPriceForClass(CabinClass.business)
                        : null,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BookingFormPage(
                        flight: flight,
                        passengers: 1,
                        cabinClass: CabinClass.business,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassPromoCard extends StatelessWidget {
  final String className;
  final double price;
  final String discount;
  final double? originalPrice;
  final VoidCallback onTap;

  const _ClassPromoCard({
    required this.className,
    required this.price,
    required this.discount,
    this.originalPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      className,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _formatCurrency(price),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.green,
                          ),
                        ),
                        if (originalPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            _formatCurrency(originalPrice!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Diskon $discount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.red[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PopularPlacesPage extends StatelessWidget {
  const PopularPlacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Popular Places')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemCount: popularPlaces.length,
            itemBuilder: (context, index) {
              final place = popularPlaces[index];
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      place.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              place.country,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// =====================
///  SEARCH FLIGHT
/// =====================

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _from = 'Jakarta';
  String _to = 'Tokyo';
  late DateTime _date;
  int _passengers = 1;
  CabinClass _cabinClass = CabinClass.economy;

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LocationSelector(
            label: 'Dari',
            value: _from,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      LocationPickerPage(initial: _from, title: 'Departure'),
                ),
              );
              if (result is String) {
                setState(() => _from = result);
              }
            },
          ),
          const SizedBox(height: 8),
          _LocationSelector(
            label: 'Ke',
            value: _to,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      LocationPickerPage(initial: _to, title: 'Arrived'),
                ),
              );
              if (result is String) {
                setState(() => _to = result);
              }
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal Berangkat'),
            subtitle: Text(_formatDate(_date)),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: now,
                lastDate: DateTime(now.year + 2),
              );
              if (picked != null) {
                setState(() => _date = picked);
              }
            },
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Penumpang'),
                  subtitle: Text('$_passengers'),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: () async {
                    final result = await showModalBottomSheet<int>(
                      context: context,
                      builder: (_) => _NumberPickerSheet(
                        initial: _passengers,
                        title: 'Jumlah Penumpang',
                      ),
                    );
                    if (result != null) {
                      setState(() => _passengers = result);
                    }
                  },
                ),
              ),
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kelas'),
                  subtitle: Text(_cabinClassLabel(_cabinClass)),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: () async {
                    final result = await showModalBottomSheet<CabinClass>(
                      context: context,
                      builder: (_) => _ClassPickerSheet(initial: _cabinClass),
                    );
                    if (result != null) {
                      setState(() => _cabinClass = result);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final appState = AppStateScope.of(context);
                final results = appState.searchFlights(
                  from: _from,
                  to: _to,
                  date: _date,
                  cabinClass: _cabinClass,
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlightListPage(
                      flights: results.flights,
                      passengers: _passengers,
                      infoMessage: results.message,
                      from: _from,
                      to: _to,
                      date: _date,
                      cabinClass: _cabinClass,
                    ),
                  ),
                );
              },
              child: const Text('Search'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const FlightScheduleSearchPage(),
                  ),
                );
              },
              child: const Text('Cari Jadwal Penerbangan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationSelector extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _LocationSelector({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.flight_takeoff),
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.keyboard_arrow_down),
      onTap: onTap,
    );
  }
}

class _NumberPickerSheet extends StatefulWidget {
  final int initial;
  final String title;
  const _NumberPickerSheet({
    required this.initial,
    required this.title,
  });
  @override
  State<_NumberPickerSheet> createState() => _NumberPickerSheetState();
}

class _NumberPickerSheetState extends State<_NumberPickerSheet> {
  late int _value;
  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  onPressed: () {
                    if (_value > 1) {
                      setState(() => _value--);
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_value', style: const TextStyle(fontSize: 24)),
                IconButton(
                  onPressed: () {
                    setState(() => _value++);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_value),
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassPickerSheet extends StatelessWidget {
  final CabinClass initial;
  const _ClassPickerSheet({required this.initial});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Kelas Penerbangan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (var c in CabinClass.values)
              ListTile(
                title: Text(_cabinClassLabel(c)),
                trailing: c == initial ? const Icon(Icons.check_circle) : null,
                onTap: () => Navigator.of(context).pop(c),
              ),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  LOCATION PICKER
/// =====================

class LocationPickerPage extends StatelessWidget {
  final String initial;
  final String title;
  const LocationPickerPage({
    super.key,
    required this.initial,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final locations = const [
      // Indonesia
      'Jakarta',
      'Surabaya',
      'Kalimantan',
      'Manado',
      'Medan',
      'Palembang',

      // Asia
      'Tokyo',
      'Singapore',
      'Bangkok',
      'Hong Kong',
      'Seoul',
      'Kuala Lumpur',
      'Manila',
      'Vietnam',

      // Middle East
      'Dubai',
      'Abu Dhabi',
      'Arab Saudi',
      'Turkey',

      // Europe
      'Belanda',
      'London',
      'Paris',
      'Rome',
      'Berlin',
      'Madrid',
      'Lisbon',
      'Athens',
      'Stockholm',
      'Prague',

      // Americas
      'Brazil',
      'New York',
      'Los Angeles',
      'Toronto',
      'Mexico City',
      'Buenos Aires',

      // Africa
      'Egypt',
      'South Africa',
      'Morocco',
    ];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: locations.length,
        itemBuilder: (context, index) {
          final loc = locations[index];
          return ListTile(
            title: Text(loc),
            trailing: loc == initial ? const Icon(Icons.check) : null,
            onTap: () => Navigator.of(context).pop(loc),
          );
        },
      ),
    );
  }
}

/// =====================
///  FLIGHT LIST
/// =====================

class FlightListPage extends StatelessWidget {
  final List<Flight> flights;
  final int passengers;
  final String infoMessage;
  final String from;
  final String to;
  final DateTime date;
  final CabinClass cabinClass;

  const FlightListPage({
    super.key,
    required this.flights,
    required this.passengers,
    required this.infoMessage,
    required this.from,
    required this.to,
    required this.date,
    required this.cabinClass,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$from-$to'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              _formatDate(date),
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ),
      ),
      body: flights.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  infoMessage.isEmpty ? 'Tidak ada penerbangan.' : infoMessage,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: flights.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final appState = AppStateScope.of(context);
                final f = flights[index];
                // Hitung harga berdasarkan cabin class
                double basePricePerPassenger = f.getPriceForClass(cabinClass);
                double pricePerPassenger = basePricePerPassenger;
                if (f.isPromo && f.discountPercentage != null) {
                  pricePerPassenger = basePricePerPassenger *
                      (1 - (f.discountPercentage! / 100));
                }
                final totalPrice = pricePerPassenger * passengers;
                final seatsLeft = appState.seatsAvailable(f, cabinClass);
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingFormPage(
                          flight: f,
                          passengers: passengers,
                          cabinClass: cabinClass,
                        ),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.flight, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  f.airline,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${f.fromAirport} (${f.from}) → ${f.toAirport} (${f.to})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_formatTime(f.departure)} - ${_formatTime(f.arrival)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_cabinClassLabel(cabinClass)} - $passengers penumpang - Sisa kursi: $seatsLeft',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _formatCurrency(totalPrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// =====================
///  BOOKING FORM
/// =====================

class BookingFormPage extends StatefulWidget {
  final Flight flight;
  final int passengers;
  final CabinClass cabinClass;
  const BookingFormPage({
    super.key,
    required this.flight,
    required this.passengers,
    required this.cabinClass,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _nameController.text = appState.userName;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.flight;

    // Hitung harga berdasarkan cabin class
    double basePricePerPassenger = f.getPriceForClass(widget.cabinClass);

    // Aplikasikan diskon jika ada
    double pricePerPassenger = basePricePerPassenger;
    if (f.isPromo && f.discountPercentage != null) {
      pricePerPassenger =
          basePricePerPassenger * (1 - (f.discountPercentage! / 100));
    }

    final totalPrice = pricePerPassenger * widget.passengers;
    final appState = AppStateScope.of(context);
    final seatsLeft = appState.seatsAvailable(f, widget.cabinClass);

    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Tiket')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            child: ListTile(
              title: Text(f.airline),
              subtitle: Text(
                '${f.fromAirport} (${f.from}) → ${f.toAirport} (${f.to})\n${_formatDate(f.departure)} ${_formatTime(f.departure)}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kelas: ${_cabinClassLabel(widget.cabinClass)} - Penumpang: ${widget.passengers} - Sisa kursi: $seatsLeft',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Nomor Telepon'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                _formatCurrency(totalPrice),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty ||
                    _phoneController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Lengkapi data penumpang terlebih dahulu',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PaymentPage(
                      flight: f,
                      passengers: widget.passengers,
                      cabinClass: widget.cabinClass,
                      name: _nameController.text.trim(),
                      phone: _phoneController.text.trim(),
                    ),
                  ),
                );
              },
              child: const Text('Lanjut Pembayaran'),
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  PAYMENT
/// =====================

class PaymentPage extends StatefulWidget {
  final Flight flight;
  final int passengers;
  final CabinClass cabinClass;
  final String name;
  final String phone;
  const PaymentPage({
    super.key,
    required this.flight,
    required this.passengers,
    required this.cabinClass,
    required this.name,
    required this.phone,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  PaymentMethod _method = PaymentMethod.visa;
  bool _usePayLater = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    // Hitung harga berdasarkan cabin class
    double basePricePerPassenger =
        widget.flight.getPriceForClass(widget.cabinClass);

    // Aplikasikan diskon jika ada
    double pricePerPassenger = basePricePerPassenger;
    if (widget.flight.isPromo && widget.flight.discountPercentage != null) {
      pricePerPassenger = basePricePerPassenger *
          (1 - (widget.flight.discountPercentage! / 100));
    }

    final total = pricePerPassenger * widget.passengers;
    final canUsePayLater = appState.payLater.available >= total;
    if (!canUsePayLater && _usePayLater) {
      _usePayLater = false;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ringkasan Penerbangan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Berangkat'),
                  Text(
                    _formatTime(widget.flight.departure),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(widget.flight.from),
                ],
              ),
              const Icon(Icons.arrow_forward),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiba'),
                  Text(
                    _formatTime(widget.flight.arrival),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(widget.flight.to),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Penumpang: ${widget.passengers} - Kelas: ${_cabinClassLabel(widget.cabinClass)}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          const Text(
            'Metode Pembayaran',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.visa,
            groupValue: _method,
            title: const Text('Kartu Kredit Visa'),
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.masterCard,
            groupValue: _method,
            title: const Text('Kartu Kredit Mastercard'),
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.atm,
            groupValue: _method,
            title: const Text('Transfer ATM / Virtual Account'),
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.qris,
            groupValue: _method,
            title: const Text('QRIS'),
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.eWallet,
            groupValue: _method,
            title: const Text('E-Wallet'),
            onChanged: (v) => setState(() => _method = v!),
          ),
          SwitchListTile(
            title: const Text('Bayar dengan TPayLater'),
            subtitle: Text(
              canUsePayLater
                  ? 'Limit tersedia: ${_formatCurrency(appState.payLater.available)}'
                  : 'Limit tidak mencukupi',
            ),
            value: _usePayLater,
            onChanged:
                canUsePayLater ? (v) => setState(() => _usePayLater = v) : null,
          ),
          const SizedBox(height: 16),
          const Text(
            'Ringkasan Harga',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '${_cabinClassLabel(widget.cabinClass)} x ${widget.passengers}:'),
              Text(_formatCurrency(basePricePerPassenger * widget.passengers)),
            ],
          ),
          if (widget.flight.isPromo &&
              widget.flight.discountPercentage != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    'Diskon ${widget.flight.discountPercentage?.toStringAsFixed(0)}%:'),
                Text(
                  '- ${_formatCurrency((basePricePerPassenger - pricePerPassenger) * widget.passengers)}',
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
          ],
          const Divider(height: 12),
          ListTile(
            title: const Text('Total'),
            trailing: Text(
              _formatCurrency(total),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final booking = appState.createBooking(
                  flight: widget.flight,
                  name: widget.name,
                  phone: widget.phone,
                  passengers: widget.passengers,
                  cabinClass: widget.cabinClass,
                  method: _usePayLater ? PaymentMethod.payLater : _method,
                  viaPayLater: _usePayLater,
                );
                if (booking == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Gagal membuat pemesanan. Kursi atau limit TPayLater tidak mencukupi.',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => ReceiptPage(booking: booking),
                  ),
                );
              },
              child: const Text('Bayar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  RECEIPT / NOTA
/// =====================

class ReceiptPage extends StatelessWidget {
  final Booking booking;
  const ReceiptPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nota Pembayaran'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Success Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green[400]!, Colors.green[700]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child:
                        Icon(Icons.check_circle, size: 48, color: Colors.green),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Transaksi Berhasil',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Terima kasih telah memesan tiket Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Booking Code
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Kode Booking',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    b.id,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Flight Details
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DETAIL PENERBANGAN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      b.flight.airline,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Route with airports
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.flight.fromAirport,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              b.flight.from,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(b.flight.departure),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Icon(Icons.flight_takeoff,
                                color: Colors.blue[400], size: 28),
                            const SizedBox(height: 4),
                            Text(
                              '${(b.flight.arrival.difference(b.flight.departure).inHours)}h ${(b.flight.arrival.difference(b.flight.departure).inMinutes % 60).toString().padLeft(2, '0')}m',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              b.flight.toAirport,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              b.flight.to,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(b.flight.arrival),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      _formatDate(b.flight.departure),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Passenger Details
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DETAIL PENUMPANG',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRowReceipt('Nama Penumpang', b.passengerName),
                    const SizedBox(height: 8),
                    _DetailRowReceipt('Nomor Telepon', b.phone),
                    const SizedBox(height: 8),
                    _DetailRowReceipt(
                        'Jumlah Penumpang', '${b.passengers} orang'),
                    const SizedBox(height: 8),
                    _DetailRowReceipt(
                      'Kelas Penerbangan',
                      _cabinClassLabel(b.cabinClass),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Details
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DETAIL PEMBAYARAN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRowReceipt(
                      'Metode Pembayaran',
                      b.viaPayLater
                          ? 'TPayLater'
                          : _paymentLabel(b.paymentMethod),
                    ),
                    const SizedBox(height: 8),
                    _DetailRowReceipt(
                      'Harga per tiket',
                      _formatCurrency(b.flight.price),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey[300]!),
                          bottom: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL PEMBAYARAN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            _formatCurrency(b.totalPrice),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _DetailRowReceipt(
                      'Tanggal Pemesanan',
                      '${_formatDate(b.bookedAt)} ${_formatTime(b.bookedAt)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Barcode
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'Bukti Pembayaran (Barcode)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FakeBarcode(data: b.id),
                  const SizedBox(height: 8),
                  Text(
                    'Tunjukkan barcode ini di bandara',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showPrintDialog(context);
                },
                icon: const Icon(Icons.print),
                label: const Text('Cetak Nota'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Nota telah dikirim ke email Anda',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Bagikan Nota'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ETicketPage(booking: booking),
                    ),
                  );
                },
                icon: const Icon(Icons.airplane_ticket),
                label: const Text('Lihat e-Tiket'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.purple,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.green,
                ),
                child: const Text('Kembali ke Beranda'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showPrintDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cetak Nota'),
        content: const Text(
          'Nota pembayaran siap dicetak.\n\n'
          'Anda dapat mencetak nota ini ke printer favorit Anda untuk bukti pembayaran resmi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Nota dikirim ke printer'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Cetak Sekarang'),
          ),
        ],
      ),
    );
  }
}

class _DetailRowReceipt extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRowReceipt(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _FakeBarcode extends StatelessWidget {
  final String data;
  const _FakeBarcode({required this.data});

  @override
  Widget build(BuildContext context) {
    final bars = [3, 1, 2, 4, 1, 3, 2, 5, 2, 3];
    return Column(
      children: [
        Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
            border: Border.all(color: Colors.black54),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in bars)
                Expanded(
                  flex: w,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.0),
                    child: Container(color: Colors.black87),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(data, style: const TextStyle(letterSpacing: 2)),
      ],
    );
  }
}

/// =====================
///  MY TRIPS
/// =====================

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

class MyTripsPage extends StatefulWidget {
  const MyTripsPage({super.key});

  @override
  State<MyTripsPage> createState() => _MyTripsPageState();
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

/// =====================
///  CONTACT SUPPORT
/// =====================

class ETicketPage extends StatelessWidget {
  final Booking booking;
  const ETicketPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Scaffold(
      appBar: AppBar(title: const Text('e-Tiket')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Tiket Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[600]!, Colors.blue[900]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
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
                          Text(
                            b.flight.airline,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Boarding Pass',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        b.flight.id,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.flight.from,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            b.flight.fromAirport,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Icon(Icons.flight, color: Colors.white, size: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            b.flight.to,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            b.flight.toAirport,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keberangkatan',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            _formatTime(b.flight.departure),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Boarding',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${(int.parse(b.flight.departure.hour.toString()) - 1).toString().padLeft(2, '0')}:${b.flight.departure.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gate',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const Text(
                            'A5',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Passenger Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'INFORMASI PENUMPANG',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Nama:'),
                        Text(
                          b.passengerName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kelas:'),
                        Text(
                          _cabinClassLabel(b.cabinClass),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kursi:'),
                        Text(
                          '${(b.passengers + 20).toString().padLeft(3, '0')}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // QR Code
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Scan untuk Check-in',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 200,
                      height: 200,
                      color: Colors.black12,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.qr_code, size: 80, color: Colors.grey),
                            const SizedBox(height: 8),
                            Text(
                              'QR: ${b.id}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('e-Tiket telah disimpan ke galeri'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.download),
                label: const Text('Unduh e-Tiket'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('e-Tiket telah dibagikan'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Bagikan e-Tiket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RatingReviewPage extends StatefulWidget {
  final Booking booking;
  const RatingReviewPage({super.key, required this.booking});

  @override
  State<RatingReviewPage> createState() => _RatingReviewPageState();
}

class _RatingReviewPageState extends State<RatingReviewPage> {
  double _rating = 5;
  final _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Rating & Review')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(widget.booking.flight.airline),
              subtitle: Text(
                '${widget.booking.flight.fromAirport} → ${widget.booking.flight.toAirport}',
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Berapa rating untuk penerbangan ini?',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  iconSize: 40,
                  icon: Icon(
                    i < _rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                  ),
                  onPressed: () => setState(() => _rating = (i + 1).toDouble()),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              '${_rating.toInt()} dari 5 bintang',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tuliskan review Anda (opsional)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Bagaimana pengalaman Anda? Apakah pelayanan, makanan, dan kenyamanan baik?',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              widget.booking.rating = _rating;
              widget.booking.reviewText = _reviewController.text.trim();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Terima kasih atas review Anda!'),
                  backgroundColor: Colors.green,
                ),
              );

              Navigator.of(context).pop();
            },
            child: const Text('Kirim Review'),
          ),
        ],
      ),
    );
  }
}

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _messages = [
    _ChatMessage(
      text: 'Selamat datang di Go Flight Customer Service',
      isBot: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    _ChatMessage(
      text: 'Ada yang bisa kami bantu?',
      isBot: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
  ];
  final _controller = TextEditingController();
  late ScrollController _scrollController;

  // Quick reply options
  final List<String> _quickReplies = [
    'Akun saya sedang bermasalah',
    'Pengajuan refund',
    'Masalah pembayaran',
    'Perubahan jadwal penerbangan',
    'Pembatalan tiket',
    'Status pemesanan',
    'Masalah dengan booking',
    'Pertanyaan lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(
        text: _controller.text,
        isBot: false,
        timestamp: DateTime.now(),
      ));

      // Simulate bot response after 1 second
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            _messages.add(_ChatMessage(
              text: _getBotResponse(_controller.text),
              isBot: true,
              timestamp: DateTime.now(),
            ));
          });
          _scrollToBottom();
        }
      });
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getBotResponse(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('akun') || lower.contains('account')) {
      return 'Kami memahami ada masalah dengan akun Anda. Bisakah Anda menjelaskan lebih detail? Apakah Anda tidak bisa login, atau ada masalah lain?';
    } else if (lower.contains('refund') || lower.contains('uang kembali')) {
      return 'Untuk pengajuan refund, silakan masukkan nomor booking Anda. Kami akan memproses refund dalam 5-7 hari kerja setelah persetujuan.';
    } else if (lower.contains('pembayaran') || lower.contains('payment')) {
      return 'Ada masalah dengan pembayaran? Cek apakah koneksi internet stabil saat melakukan pembayaran. Jika masalah berlanjut, coba gunakan metode pembayaran lain.';
    } else if (lower.contains('jadwal') || lower.contains('ubah')) {
      return 'Untuk mengubah jadwal, hubungi customer service kami. Anda bisa mengubah jadwal hingga 24 jam sebelum keberangkatan dengan biaya perubahan sesuai kebijakan kami.';
    } else if (lower.contains('batal') || lower.contains('cancel')) {
      return 'Untuk membatalkan tiket, silakan ke menu "My Trips" dan pilih flight yang ingin dibatalkan. Pembatalan dapat dilakukan hingga 24 jam sebelum keberangkatan.';
    } else if (lower.contains('status') || lower.contains('pesanan')) {
      return 'Cek status pemesanan Anda di menu "My Trips". Anda bisa melihat detail flight, status pembayaran, dan status keberangkatan.';
    } else if (lower.contains('booking')) {
      return 'Ada masalah saat booking? Pastikan semua data penumpang sudah lengkap dan benar. Jika masalah berlanjut, coba refresh halaman atau gunakan browser lain.';
    } else {
      return 'Terima kasih atas pertanyaannya. Tim customer service kami akan membantu Anda sesegera mungkin. Bisakah Anda menjelaskan masalah Anda lebih detail?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Chat Support'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Align(
                    alignment: msg.isBot
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: msg.isBot
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isBot ? Colors.grey[200] : Colors.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            msg.text,
                            style: TextStyle(
                              color: msg.isBot ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                          style:
                              const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Quick reply buttons
          if (_messages.length <= 2)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: _quickReplies.map((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ElevatedButton(
                      onPressed: () {
                        _controller.text = reply;
                        _sendMessage();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[100],
                        foregroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(reply),
                    ),
                  );
                }).toList(),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
  });
}

/// =====================
///  FLIGHT STATUS
/// =====================

class FlightStatusPage extends StatefulWidget {
  const FlightStatusPage({super.key});

  @override
  State<FlightStatusPage> createState() => _FlightStatusPageState();
}

class _FlightStatusPageState extends State<FlightStatusPage> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.translate('flightStatus'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: appState.flights
            .map(
              (f) => Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                f.airline,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${f.fromAirport} → ${f.toAirport}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              _statusDot(f.status),
                              const SizedBox(height: 4),
                              Text(
                                localizations.translate(_statusLabel(f.status)),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _statusColor(f.status),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatTime(f.departure)),
                          const Icon(Icons.flight_takeoff, size: 18),
                          Text(_formatTime(f.arrival)),
                        ],
                      ),
                      Text(
                        _formatDate(f.departure),
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Color _statusColor(FlightStatusType status) {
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
}

/// =====================
///  MENU / PROFILE / TPayLater / SETTINGS
/// =====================

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Akun & Pembayaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: CircleAvatar(
                child: appState.profilePhotoAsset != null
                    ? ClipOval(
                        child: Image.asset(
                          appState.profilePhotoAsset!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.person),
              ),
              title: Text(appState.userName),
              subtitle: Text(
                'Masuk dengan ${appState.userEmail}',
              ),
              trailing: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
                child: const Text('Lihat Profil'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'TPayLater',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('TPayLater'),
              subtitle: const Text('Ada promo spesial untuk pengguna baru'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TPayLaterPage()),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Pembayaran'),
              subtitle: const Text(
                'Atur semua pembayaran yang disimpan',
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaymentMethodsPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat Pembayaran'),
              subtitle: const Text(
                'Lihat semua transaksi pemesanan Anda',
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaymentHistoryPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Dukungan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Hubungi Customer Service'),
              subtitle: const Text('Chat dengan tim support kami'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ContactSupportPage(),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Pusat Bantuan'),
              subtitle: const Text('FAQ dan panduan penggunaan'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HelpCenterPage()),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Tentang Aplikasi'),
              subtitle: const Text('Versi 1.0.0'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go Flight v1.0.0 - Build 001'),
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

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileEditPage()),
                );
              },
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                child: appState.profilePhotoAsset != null
                    ? ClipOval(
                        child: _buildProfileImage(appState.profilePhotoAsset!),
                      )
                    : const Icon(Icons.person, size: 50),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              appState.userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 4),
            Text(appState.userEmail),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileEditPage()),
                );
              },
              child: const Text('Ubah Profil'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(String photoPath) {
    try {
      // Check if it's a file path or asset path
      if (photoPath.startsWith('/')) {
        return Image.file(
          File(photoPath),
          fit: BoxFit.cover,
        );
      } else {
        return Image.asset(
          photoPath,
          fit: BoxFit.cover,
        );
      }
    } catch (e) {
      return const Icon(Icons.person, size: 50);
    }
  }
}

/// =====================
///  EDIT PROFIL (USERNAME + EMAIL SAJA)
/// =====================

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});
  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _initialized = false;
  String? _selectedImagePath;
  bool _isLoadingImage = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _nameController = TextEditingController(text: appState.userName);
      _emailController = TextEditingController(text: appState.userEmail);
      _selectedImagePath = appState.profilePhotoAsset;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery({bool withCrop = true}) async {
    try {
      setState(() => _isLoadingImage = true);
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        if (withCrop) {
          await _cropImage(pickedFile.path);
        } else {
          setState(() {
            _selectedImagePath = pickedFile.path;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingImage = false);
      }
    }
  }

  Future<void> _pickImageFromCamera({bool withCrop = true}) async {
    try {
      setState(() => _isLoadingImage = true);
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        if (withCrop) {
          await _cropImage(pickedFile.path);
        } else {
          setState(() {
            _selectedImagePath = pickedFile.path;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingImage = false);
      }
    }
  }

  Future<void> _cropImage(String imagePath) async {
    // Show a simple crop preview dialog
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Preview Foto Profil',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Container(
              color: Colors.grey[200],
              constraints: BoxConstraints(
                maxHeight: 300,
                maxWidth: 300,
              ),
              child: Image.file(
                File(imagePath),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Batal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedImagePath = imagePath;
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Foto dipilih'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Gunakan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Pilih Foto Profil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          leading: const Icon(Icons.camera_alt),
                          title: const Text('Ambil Foto Dari Kamera'),
                          subtitle: const Text('dengan preview'),
                          onTap: () {
                            Navigator.pop(ctx);
                            _pickImageFromCamera(withCrop: true);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.photo_library),
                          title: const Text('Pilih Dari Galeri'),
                          subtitle: const Text('dengan preview'),
                          onTap: () {
                            Navigator.pop(ctx);
                            _pickImageFromGallery(withCrop: true);
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.image_outlined),
                          title:
                              const Text('Pilih Dari Galeri (Tanpa Preview)'),
                          onTap: () {
                            Navigator.pop(ctx);
                            _pickImageFromGallery(withCrop: false);
                          },
                        ),
                        if (_selectedImagePath != null)
                          ListTile(
                            leading:
                                const Icon(Icons.delete, color: Colors.red),
                            title: const Text('Hapus Foto',
                                style: TextStyle(color: Colors.red)),
                            onTap: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _selectedImagePath = null;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Foto profil dihapus'),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
            child: Center(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      child: _isLoadingImage
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : _selectedImagePath != null
                              ? ClipOval(
                                  child: Image.file(
                                    File(_selectedImagePath!),
                                    fit: BoxFit.cover,
                                    width: 120,
                                    height: 120,
                                  ),
                                )
                              : const Icon(Icons.person,
                                  size: 60, color: Colors.grey),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).primaryColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _selectedImagePath != null
                  ? 'Tap untuk mengubah foto'
                  : 'Tap untuk memilih foto profil',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Username',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Masukkan username',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Email',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'example@email.com',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Username tidak boleh kosong'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                if (_emailController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Email tidak boleh kosong'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                appState.updateProfile(
                  name: _nameController.text.trim(),
                  email: _emailController.text.trim(),
                );
                if (_selectedImagePath != null) {
                  appState.setProfilePhotoAsset(_selectedImagePath!);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('? Profil berhasil diperbarui'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: const Text(
                'Simpan Perubahan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  TPayLater
/// =====================

class TPayLaterPage extends StatelessWidget {
  const TPayLaterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final acc = appState.payLater;

    return Scaffold(
      appBar: AppBar(title: const Text('TPayLater')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bayar tiket pesawat nanti\nlebih fleksibel bersama PT. Maju Bersama.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Limit Kamu',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Limit tersedia'),
                      Text(_formatCurrency(acc.available)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Limit'),
                      Text(_formatCurrency(acc.limit)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: acc.used / acc.limit,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => const _TPayLaterIncreaseSheet(),
                      );
                    },
                    icon: const Icon(Icons.support_agent),
                    label: const Text(
                        'Ajukan kenaikan limit via CS PT. Maju Bersama'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Tagihan Aktif'),
              subtitle: Text(_formatCurrency(acc.used)),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('Bayar Sekarang'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat Transaksi Tiket',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (appState.payLaterBookings.isEmpty)
            const Text('Belum ada transaksi dengan TPayLater.'),
          for (final b in appState.payLaterBookings)
            ListTile(
              leading: const Icon(Icons.flight),
              title: Text(b.flight.airline),
              subtitle: Text('${b.flight.from}-${b.flight.to}'),
              trailing: Text(_formatCurrency(b.totalPrice)),
            ),
        ],
      ),
    );
  }
}

class _TPayLaterIncreaseSheet extends StatelessWidget {
  const _TPayLaterIncreaseSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajukan Kenaikan Limit TPayLater',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text(
              'Untuk menaikkan limit TPayLater PT. Maju Bersama, kamu perlu:\n'
              '1. Hubungi CS (chat / telepon)\n'
              '2. Lengkapi verifikasi KTP & selfie\n'
              '3. Tunggu proses review maksimal 1x24 jam.\n\n'
              'Di aplikasi produksi, proses ini akan terhubung ke sistem verifikasi resmi.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ContactSupportPage(),
                      ),
                    );
                  },
                  child: const Text('Hubungi CS Sekarang'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // tutup bottom sheet
                    Future.microtask(() {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Bukti Pengajuan ke CS'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Pengajuan kenaikan limit kamu sudah tercatat oleh CS PT. Maju Bersama.\n'
                                'Simpan barcode ini sebagai bukti.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              _FakeBarcode(
                                data:
                                    'CS-${DateTime.now().millisecondsSinceEpoch % 100000}',
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tunjukkan barcode ini ke CS jika diminta.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    });
                  },
                  child: const Text('Sudah Mengajukan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  PAYMENT HISTORY
/// =====================

class PaymentHistoryPage extends StatelessWidget {
  const PaymentHistoryPage({super.key});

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

class _PaymentHistoryDetailSheet extends StatelessWidget {
  final Booking booking;
  const _PaymentHistoryDetailSheet({required this.booking});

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

/// =====================
///  PAYMENT METHODS
/// =====================

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Metode Pembayaran')),
      body: ListView.builder(
        itemCount: appState.paymentAccounts.length + 1,
        itemBuilder: (context, index) {
          if (index == appState.paymentAccounts.length) {
            return ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Tambahkan akun'),
              subtitle: const Text(
                'Tambah kartu / rekening / e-wallet baru',
              ),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (_) => const _AddPaymentAccountSheet(),
                );
              },
            );
          }
          final acc = appState.paymentAccounts[index];
          return ListTile(
            leading: const Icon(Icons.credit_card),
            title: Text(acc.label),
            subtitle: Text(acc.type),
          );
        },
      ),
    );
  }
}

class _AddPaymentAccountSheet extends StatefulWidget {
  const _AddPaymentAccountSheet();

  @override
  State<_AddPaymentAccountSheet> createState() =>
      _AddPaymentAccountSheetState();
}

class _AddPaymentAccountSheetState extends State<_AddPaymentAccountSheet> {
  final _labelController = TextEditingController();
  final _typeController = TextEditingController(text: 'Bank / E-Wallet');

  @override
  void dispose() {
    _labelController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tambahkan Akun Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Nama Akun (contoh: BCA **** 1234)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _typeController,
              decoration: const InputDecoration(
                labelText: 'Tipe (contoh: Bank, E-Wallet)',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_labelController.text.trim().isEmpty) {
                  return;
                }
                appState.addPaymentAccount(
                  PaymentAccount(
                    label: _labelController.text.trim(),
                    type: _typeController.text.trim(),
                  ),
                );
                Navigator.of(context).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  SETTINGS + ABOUT / TERMS / VERSION
/// =====================

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('Pengaturan Profil'),
            tileColor: Colors.black12,
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit Profil'),
            subtitle: const Text('Ubah username dan email'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileEditPage()),
              );
            },
          ),
          const ListTile(
            title: Text('Akun & Keamanan'),
            tileColor: Colors.black12,
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Ubah Password'),
            subtitle: const Text('Perbarui password Anda'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy & Keamanan'),
            subtitle: const Text('Kelola data pribadi dan privasi'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacySecurityPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.devices),
            title: const Text('Perangkat Tersambung'),
            subtitle: const Text('Kelola sesi login Anda'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConnectedDevicesPage()),
              );
            },
          ),
          const ListTile(
            title: Text('Akun & Bahasa'),
            tileColor: Colors.black12,
          ),
          ListTile(
            leading: const Icon(Icons.monetization_on_outlined),
            title: const Text('Mata Uang'),
            subtitle: Text(appState.currency),
            onTap: () async {
              final res = await showModalBottomSheet<String>(
                context: context,
                builder: (_) => const _CurrencyPickerSheet(),
              );
              if (res != null) appState.setCurrency(res);
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Bahasa'),
            subtitle: Text(appState.language),
            onTap: () async {
              final res = await showModalBottomSheet<String>(
                context: context,
                builder: (_) => const _LanguagePickerSheet(),
              );
              if (res != null) appState.setLanguage(res);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_none),
            title: const Text('Notifikasi'),
            subtitle: const Text(
              'Aktifkan pemberitahuan promo & status tiket',
            ),
            value: appState.notificationEnabled,
            onChanged: appState.toggleNotification,
          ),
          const ListTile(
            title: Text('Tentang Aplikasi'),
            tileColor: Colors.black12,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versi App'),
            subtitle: const Text('1.0.0 (GoFlight by PT. Maju Bersama)'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AppVersionPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Syarat & Ketentuan'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TermsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.business_outlined),
            title: const Text('Tentang Kami'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AboutUsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () {
              appState.logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }
}

class _CurrencyPickerSheet extends StatelessWidget {
  const _CurrencyPickerSheet();

  @override
  Widget build(BuildContext context) {
    final options = const [
      'Rupiah Indonesia',
      'US Dollar',
      'Euro',
      'Yen Jepang',
    ];
    return SafeArea(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: options.length,
        itemBuilder: (context, index) {
          final o = options[index];
          return ListTile(
            title: Text(o),
            onTap: () => Navigator.of(context).pop(o),
          );
        },
      ),
    );
  }
}

class _LanguagePickerSheet extends StatelessWidget {
  const _LanguagePickerSheet();

  @override
  Widget build(BuildContext context) {
    final options = const [
      'Indonesia',
      'English',
    ];
    return SafeArea(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: options.length,
        itemBuilder: (context, index) {
          final o = options[index];
          return ListTile(
            title: Text(o),
            onTap: () => Navigator.of(context).pop(o),
          );
        },
      ),
    );
  }
}

/// =====================
///  ABOUT / TERMS / VERSION PAGES
/// =====================

class AppVersionPage extends StatelessWidget {
  const AppVersionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Versi Aplikasi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'GoFlight 1.0.0',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Dikembangkan oleh PT. Maju Bersama.'),
            SizedBox(height: 16),
            Text(
              'Fitur utama:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text('  Pencarian & pemesanan tiket pesawat'),
            Text('  Pembayaran dengan ATM, QRIS, e-Wallet & TPayLater'),
            Text('  My Trips & riwayat perjalanan'),
            Text('  TPayLater dengan pengajuan kenaikan limit via CS'),
            Text('  Pengaturan akun & profil seperti aplikasi komersial'),
          ],
        ),
      ),
    );
  }
}

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyleTitle =
        const TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    return Scaffold(
      appBar: AppBar(title: const Text('Syarat & Ketentuan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dengan menggunakan aplikasi GoFlight yang dikembangkan oleh '
              'PT. Maju Bersama, kamu dianggap telah membaca, memahami, dan '
              'menyetujui Syarat & Ketentuan berikut:',
            ),
            const SizedBox(height: 16),
            Text('1. Penggunaan Akun', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Pengguna bertanggung jawab atas kerahasiaan akun dan password.\n'
              '  Aktivitas yang terjadi di dalam akun menjadi tanggung jawab pengguna.\n'
              '  PT. Maju Bersama tidak bertanggung jawab atas penyalahgunaan akun akibat kelalaian pengguna.',
            ),
            const SizedBox(height: 12),
            Text('2. Pemesanan & Pembayaran', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Data penerbangan yang ditampilkan bersifat simulasi untuk keperluan tugas kuliah / demo.\n'
              '  Bukti pembayaran & barcode yang tampil di dalam aplikasi hanya contoh (dummy).\n'
              '  Tidak ada transaksi finansial nyata yang diproses oleh aplikasi ini.',
            ),
            const SizedBox(height: 12),
            Text('3. TPayLater', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Fitur TPayLater di aplikasi ini adalah simulasi milik PT. Maju Bersama.\n'
              '  Proses verifikasi KTP, selfie, dan CS hanya digambarkan sebagai alur logika sistem.\n'
              '  Limit dan tagihan yang muncul bukan merupakan hutang nyata.',
            ),
            const SizedBox(height: 12),
            Text('4. Data Pribadi', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '  Nama dan email yang dimasukkan hanya disimpan secara lokal selama aplikasi berjalan.\n'
              '  Versi ini tidak mengirimkan data ke server mana pun.\n'
              '  Untuk produksi, PT. Maju Bersama dapat menambahkan kebijakan privasi terpisah.',
            ),
            const SizedBox(height: 12),
            Text('5. Perubahan Ketentuan', style: textStyleTitle),
            const SizedBox(height: 4),
            const Text(
              '• PT. Maju Bersama berhak mengubah Syarat & Ketentuan kapan saja untuk keperluan pengembangan lanjutan.',
            ),
            const SizedBox(height: 24),
            const Text(
              'Catatan: Dokumen ini dibuat untuk mendukung tugas kuliah dan '
              'dapat dijadikan lampiran laporan.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(height: 1.4);
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Kami')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'PT. Maju Bersama',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'Pengembang Aplikasi GoFlight',
              style: TextStyle(color: Colors.blueGrey),
            ),
            SizedBox(height: 8),
            Text(
              'PT. Maju Bersama adalah perusahaan yang berfokus pada solusi '
              'teknologi perjalanan (travel technology) untuk membantu pengguna '
              'mendapatkan pengalaman pemesanan tiket yang mudah, cepat, dan aman.\n',
              style: bodyStyle,
            ),
            SizedBox(height: 8),
            Text(
              'Visi',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Menjadi mitra perjalanan digital yang dapat diandalkan, '
              'mulai dari tahap perencanaan, pemesanan, hingga menikmati perjalanan.',
              style: bodyStyle,
            ),
            SizedBox(height: 8),
            Text(
              'Misi',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '• Menghadirkan aplikasi dengan UI/UX modern dan mudah digunakan.\n'
              '• Menyediakan fitur mirip aplikasi komersial (seperti Traveloka) '
              'namun tetap ringan untuk kebutuhan edukasi.\n'
              '• Mengedukasi pengguna dan mahasiswa tentang alur bisnis pemesanan tiket pesawat.\n',
              style: bodyStyle,
            ),
            SizedBox(height: 8),
            Text(
              'Tentang GoFlight',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'GoFlight adalah aplikasi simulasi pemesanan tiket pesawat '
              'yang dikembangkan sebagai bagian dari tugas kuliah dan dapat '
              'dikembangkan lebih lanjut menjadi produk nyata.\n'
              'Di masa depan, GoFlight dapat dihubungkan ke API penerbangan, '
              'gateway pembayaran resmi, dan sistem loyalty.',
              style: bodyStyle,
            ),
          ],
        ),
      ),
    );
  }
}

/// =====================
///  ACCOUNT & SECURITY PAGES
/// =====================

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  late TextEditingController _oldPasswordCtrl;
  late TextEditingController _newPasswordCtrl;
  late TextEditingController _confirmPasswordCtrl;
  bool _showOldPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _oldPasswordCtrl = TextEditingController();
    _newPasswordCtrl = TextEditingController();
    _confirmPasswordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _oldPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _changePassword() {
    if (_oldPasswordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan password lama Anda')),
      );
      return;
    }
    if (_newPasswordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan password baru')),
      );
      return;
    }
    if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak cocok')),
      );
      return;
    }
    if (_newPasswordCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password berhasil diubah')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Password')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Untuk keamanan akun Anda, gunakan password yang kuat dan unik.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _oldPasswordCtrl,
            obscureText: !_showOldPassword,
            decoration: InputDecoration(
              labelText: 'Password Lama',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                    _showOldPassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () =>
                    setState(() => _showOldPassword = !_showOldPassword),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _newPasswordCtrl,
            obscureText: !_showNewPassword,
            decoration: InputDecoration(
              labelText: 'Password Baru',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                    _showNewPassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () =>
                    setState(() => _showNewPassword = !_showNewPassword),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmPasswordCtrl,
            obscureText: !_showConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Konfirmasi Password Baru',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_showConfirmPassword
                    ? Icons.visibility
                    : Icons.visibility_off),
                onPressed: () => setState(
                    () => _showConfirmPassword = !_showConfirmPassword),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _changePassword,
            child: const Text('Ubah Password'),
          ),
        ],
      ),
    );
  }
}

class PrivacySecurityPage extends StatefulWidget {
  const PrivacySecurityPage({super.key});
  @override
  State<PrivacySecurityPage> createState() => _PrivacySecurityPageState();
}

class _PrivacySecurityPageState extends State<PrivacySecurityPage> {
  bool _shareProfile = false;
  bool _publicProfile = false;
  bool _allowDataAnalytics = true;
  bool _twoFactorEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Keamanan')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Bagikan Profil'),
            subtitle: const Text('Izinkan orang lain melihat profil Anda'),
            trailing: Switch(
              value: _shareProfile,
              onChanged: (v) => setState(() => _shareProfile = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Profil Publik'),
            subtitle: const Text('Buat profil Anda dapat dilihat publik'),
            trailing: Switch(
              value: _publicProfile,
              onChanged: (v) => setState(() => _publicProfile = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Data Analytics'),
            subtitle: const Text('Bantu kami memperbaiki layanan'),
            trailing: Switch(
              value: _allowDataAnalytics,
              onChanged: (v) => setState(() => _allowDataAnalytics = v),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Verifikasi Dua Faktor'),
            subtitle: const Text('Tingkatkan keamanan akun Anda'),
            trailing: Switch(
              value: _twoFactorEnabled,
              onChanged: (v) {
                setState(() => _twoFactorEnabled = v);
                if (v) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Verifikasi dua faktor diaktifkan'),
                    ),
                  );
                }
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'Data Pribadi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Hapus Akun'),
                  subtitle: const Text('Hapus semua data pribadi Anda'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Hapus Akun?'),
                        content: const Text(
                          'Tindakan ini tidak dapat dibatalkan. Semua data Anda akan dihapus permanen.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Akun dihapus'),
                                ),
                              );
                            },
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConnectedDevicesPage extends StatelessWidget {
  const ConnectedDevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final hasDevice = appState.connectedDeviceId != null &&
        appState.connectedDeviceId!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Perangkat Tersambung')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Kelola perangkat yang terhubung dengan akun Anda',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          if (hasDevice)
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone_android, color: Colors.blue),
                title: Text(appState.connectedDeviceName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(appState.connectedDeviceType),
                    const Text('Aktif sekarang',
                        style: TextStyle(color: Colors.green)),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      child: Text('Detail'),
                    ),
                    PopupMenuItem(
                      child: const Text('Logout'),
                      onTap: () {
                        appState.logout();
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tidak ada perangkat yang terhubung'),
              ),
            ),
          const SizedBox(height: 24),
          const Text(
            'Tips Keamanan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '• Logout dari perangkat yang tidak lagi Anda gunakan\n'
            '• Jangan bagikan password Anda kepada siapa pun\n'
            '• Gunakan password yang kuat dan unik\n'
            '• Perbarui aplikasi secara berkala',
            style: TextStyle(color: Colors.grey, height: 1.6),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  HELP & SUPPORT PAGES
/// =====================

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final faqItems = [
      {
        'question': 'Bagaimana cara memesan tiket penerbangan?',
        'answer':
            '1. Buka aplikasi GoFlight\n2. Pilih menu Penerbangan\n3. Masukkan kota asal dan tujuan\n4. Pilih tanggal keberangkatan\n5. Cari dan pilih penerbangan\n6. Lanjutkan ke pembayaran'
      },
      {
        'question': 'Bagaimana cara membatalkan pemesanan?',
        'answer':
            'Anda dapat membatalkan pemesanan melalui menu "Perjalanan Saya" jika masih ada kursi tersedia dan penerbangan belum terbang. Akan ada biaya pembatalan sesuai kebijakan maskapai.'
      },
      {
        'question': 'Metode pembayaran apa saja yang tersedia?',
        'answer':
            'GoFlight menerima pembayaran melalui:\n• Kartu Kredit (Visa, Mastercard)\n• Transfer Bank (ATM/VA)\n• QRIS\n• E-Wallet\n• TPayLater'
      },
      {
        'question': 'Bagaimana cara menggunakan promo?',
        'answer':
            'Promo otomatis diterapkan saat Anda memilih penerbangan yang memiliki tanda promo. Diskon akan ditampilkan saat checkout.'
      },
      {
        'question': 'Apakah ada fitur e-tiket mobile?',
        'answer':
            'Ya! Anda dapat mengunduh e-tiket digital (boarding pass) dari menu "Perjalanan Saya" setelah pembayaran berhasil.'
      },
      {
        'question': 'Bagaimana cara menghubungi customer service?',
        'answer':
            'Gunakan fitur "Hubungi Customer Service" di menu Dukungan. Tim kami siap membantu Anda 24/7.'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: faqItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = faqItems[index];
          return Card(
            child: ExpansionTile(
              title: Text(
                item['question']!,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    item['answer']!,
                    style: const TextStyle(height: 1.6),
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

/// =====================
///  FLIGHT SCHEDULE SEARCH PAGE
/// =====================

class FlightScheduleSearchPage extends StatefulWidget {
  const FlightScheduleSearchPage({super.key});
  @override
  State<FlightScheduleSearchPage> createState() =>
      _FlightScheduleSearchPageState();
}

class _FlightScheduleSearchPageState extends State<FlightScheduleSearchPage> {
  late TextEditingController _searchCtrl;
  List<Flight> _searchResults = [];
  bool _isSearching = false;
  bool _hasSearched = false; // Track if user has clicked search

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _searchFlights() {
    final query = _searchCtrl.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = true;
      });
      return;
    }

    setState(() => _isSearching = true);

    final appState = AppStateScope.of(context);
    final results = appState.flights
        .where((f) =>
            f.from.toLowerCase().contains(query) ||
            f.to.toLowerCase().contains(query) ||
            f.airline.toLowerCase().contains(query))
        .toList();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
          _hasSearched = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Jadwal Penerbangan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              labelText: 'Cari kota/negara (cth: Jakarta, Tokyo)',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {
                          _searchResults = [];
                          _hasSearched = false;
                        });
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _searchFlights(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _searchFlights,
              child: const Text('Cari'),
            ),
          ),
          const SizedBox(height: 24),
          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_hasSearched &&
              _searchResults.isEmpty &&
              _searchCtrl.text.isNotEmpty)
            Center(
              child: Column(
                children: [
                  const Icon(Icons.flight_takeoff_outlined,
                      size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('Tidak ada penerbangan ditemukan'),
                ],
              ),
            )
          else if (_searchResults.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ditemukan ${_searchResults.length} penerbangan',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final flight = _searchResults[index];
                    return Card(
                      child: ListTile(
                        leading: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _statusDot(flight.status),
                            const SizedBox(height: 4),
                            Text(
                              _statusLabel(flight.status),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        title: Text(
                          '${flight.from} → ${flight.to}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${flight.airline} • ${flight.fromAirport}-${flight.toAirport}',
                            ),
                            Text(
                              'Jadwal: ${_formatTime(flight.departure)} - ${_formatTime(flight.arrival)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              'Tanggal: ${_formatDate(flight.departure)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatCurrency(flight.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _cabinClassLabel(flight.cabinClass),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            builder: (_) => _FlightDetailSheet(flight: flight),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _FlightDetailSheet extends StatefulWidget {
  final Flight flight;
  const _FlightDetailSheet({required this.flight});

  @override
  State<_FlightDetailSheet> createState() => _FlightDetailSheetState();
}

class _FlightDetailSheetState extends State<_FlightDetailSheet> {
  int _selectedPassengers = 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Penerbangan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.flight.fromAirport,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(widget.flight.from),
                        ],
                      ),
                      const Icon(Icons.arrow_forward),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.flight.toAirport,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(widget.flight.to),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(_formatTime(widget.flight.departure)),
                          const SizedBox(height: 4),
                          Text(_formatDate(widget.flight.departure)),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Durasi'),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.flight.arrival.difference(widget.flight.departure).inHours}h ${widget.flight.arrival.difference(widget.flight.departure).inMinutes % 60}m',
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(_formatTime(widget.flight.arrival)),
                          const SizedBox(height: 4),
                          Text(_formatDate(widget.flight.arrival)),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Maskapai'),
                          const SizedBox(height: 4),
                          Text(widget.flight.airline,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Status'),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _statusDot(widget.flight.status),
                              const SizedBox(width: 8),
                              Text(_statusLabel(widget.flight.status),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kelas'),
                          const SizedBox(height: 4),
                          Text(_cabinClassLabel(widget.flight.cabinClass),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Harga'),
                          const SizedBox(height: 4),
                          Text(
                              _formatCurrency(widget.flight
                                  .getPriceForClass(widget.flight.cabinClass)),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                fontSize: 16,
                              )),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jumlah Penumpang',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: _selectedPassengers > 1
                                ? () {
                                    setState(() => _selectedPassengers--);
                                  }
                                : null,
                          ),
                          SizedBox(
                            width: 50,
                            child: Text(
                              '$_selectedPassengers',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: _selectedPassengers < 9
                                ? () {
                                    setState(() => _selectedPassengers++);
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Total: ${_formatCurrency(widget.flight.getPriceForClass(widget.flight.cabinClass) * _selectedPassengers)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingFormPage(
                          flight: widget.flight,
                          passengers: _selectedPassengers,
                          cabinClass: widget.flight.cabinClass,
                        ),
                      ),
                    );
                  },
                  child: const Text('Pesan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// =====================
///  HELPERS
/// =====================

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

String _statusLabel(FlightStatusType s) {
  switch (s) {
    case FlightStatusType.idle:
      return 'Idle';
    case FlightStatusType.onTime:
      return 'On Time';
    case FlightStatusType.delayed:
      return 'Delayed';
    case FlightStatusType.cancelled:
      return 'Cancelled';
  }
}

Widget _statusDot(FlightStatusType s) {
  Color c;
  switch (s) {
    case FlightStatusType.idle:
      c = Colors.blueGrey;
      break;
    case FlightStatusType.onTime:
      c = Colors.green;
      break;
    case FlightStatusType.delayed:
      c = Colors.orange;
      break;
    case FlightStatusType.cancelled:
      c = Colors.red;
      break;
  }
  return CircleAvatar(radius: 8, backgroundColor: c);
}

/// =====================
///  LOCALIZATION
/// =====================

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  // Translation map with all languages
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'home': 'Home',
      'flight': 'Flight',
      'myTrips': 'My Trips',
      'menu': 'Menu',
      'promo': 'Promo',
      'promoDescription': 'Get exclusive discounts on your next flight',
      'cancel': 'Cancel',
      'goFlight': 'Go Flight',
      'searchFlightStatus': 'Search Flight Status',
      'from': 'From',
      'to': 'To',
      'date': 'Date',
      'search': 'Search',
      'noSearchResults': 'No search results found',
      'settings': 'Settings',
      'profileSettings': 'Profile Settings',
      'editProfile': 'Edit Profile',
      'updateProfile': 'Update Your Profile',
      'accountSecurity': 'Account Security',
      'privacySettings': 'Privacy Settings',
      'hideProfile': 'Hide Profile',
      'accountLanguage': 'Account Language',
      'currencySettings': 'Currency Settings',
      'languageSettings': 'Language Settings',
      'notificationSettings': 'Notification Settings',
      'aboutApp': 'About App',
      'version': 'Version 1.0.0',
      'termsAndConditions': 'Terms and Conditions',
      'aboutUs': 'About Us',
      'email': 'Email',
      'password': 'Password',
      'login': 'Login',
      'forgotPassword': 'Forgot Password?',
      'noAccount': 'Don\'t have an account?',
      'orLoginWith': 'Or login with',
      'findBestTickets': 'Find Best Tickets',
      'invalidEmailFormat': 'Invalid email format',
      'accountNotFound': 'Account not found. Please register first',
      'cancelTicket': 'Cancel Ticket',
      'flightStatus': 'Flight Status',
      'onTime': 'On Time',
      'delayed': 'Delayed',
      'cancelled': 'Cancelled',
      'idle': 'Ready to Depart',
      'refreshStatus': 'Refresh Status',
      'setReminder': 'Set Reminder',
      'reminderSet': 'Flight reminder has been set',
    },
    'id': {
      'home': 'Beranda',
      'flight': 'Penerbangan',
      'myTrips': 'Perjalanan Saya',
      'menu': 'Menu',
      'promo': 'Promo',
      'promoDescription':
          'Dapatkan diskon eksklusif untuk penerbangan berikutnya',
      'cancel': 'Batal',
      'goFlight': 'Go Flight',
      'searchFlightStatus': 'Cari Status Penerbangan',
      'from': 'Dari',
      'to': 'Ke',
      'date': 'Tanggal',
      'search': 'Cari',
      'noSearchResults': 'Tidak ada hasil pencarian',
      'settings': 'Pengaturan',
      'profileSettings': 'Pengaturan Profil',
      'editProfile': 'Ubah Profil',
      'updateProfile': 'Perbarui Profil Anda',
      'accountSecurity': 'Keamanan Akun',
      'privacySettings': 'Pengaturan Privasi',
      'hideProfile': 'Sembunyikan Profil',
      'accountLanguage': 'Bahasa Akun',
      'currencySettings': 'Pengaturan Mata Uang',
      'languageSettings': 'Pengaturan Bahasa',
      'notificationSettings': 'Pengaturan Notifikasi',
      'aboutApp': 'Tentang Aplikasi',
      'version': 'Versi 1.0.0',
      'termsAndConditions': 'Syarat dan Ketentuan',
      'aboutUs': 'Tentang Kami',
      'email': 'Email',
      'password': 'Kata Sandi',
      'login': 'Masuk',
      'forgotPassword': 'Lupa Kata Sandi?',
      'noAccount': 'Belum punya akun?',
      'orLoginWith': 'Atau masuk dengan',
      'findBestTickets': 'Temukan Tiket Terbaik',
      'invalidEmailFormat': 'Format email tidak valid',
      'accountNotFound': 'Akun tidak ditemukan. Silakan daftar terlebih dahulu',
      'cancelTicket': 'Batalkan Tiket',
      'flightStatus': 'Status Penerbangan',
      'onTime': 'Tepat Waktu',
      'delayed': 'Delay',
      'cancelled': 'Dibatalkan',
      'idle': 'Siap Berangkat',
      'refreshStatus': 'Perbarui Status',
      'setReminder': 'Atur Pengingat',
      'reminderSet': 'Pengingat penerbangan telah diatur',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('id'));
  }
}

/// Delegate for localization
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'id'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

/// Extension on BuildContext for easy translation
extension TranslationExtension on BuildContext {
  String trans(String key) {
    return AppLocalizations.of(this).translate(key);
  }
}
