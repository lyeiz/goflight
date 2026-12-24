import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../database/airport_database.dart';

/// Manager untuk state aplikasi Go Flight
class AppState extends ChangeNotifier {
  // =====================
  // Device Tracking
  // =====================
  String? connectedDeviceId = 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
  String connectedDeviceName = 'Android Device';
  String connectedDeviceType = 'Mobile';

  // =====================
  // User Authentication
  // =====================
  bool isLoggedIn = false;
  String? loginError;
  String userName = '';
  String userEmail = '';
  String userRole = 'user'; // 'user' atau 'admin'
  String? profilePhotoAsset;
  String? currentLoginProvider; // google, facebook, email
  String? userProfilePhotoUrl; // URL dari social media

  // =====================
  // User Accounts & Credits
  // =====================
  PayLaterAccount payLater = PayLaterAccount(limit: 5000000, used: 1500000);

  // =====================
  // Data Storage
  // =====================
  List<Flight> flights = [];
  List<Booking> bookings = [];
  List<PaymentAccount> paymentAccounts = [];
  List<User> registeredUsers = [];

  // =====================
  // Promo & Discount
  // =====================
  String? appliedPromoCode;
  String? appliedDiscount;
  double discountPercentage = 0.0;

  // =====================
  // Settings
  // =====================
  String currency = 'Rupiah Indonesia';
  String language = 'Indonesia'; // Default bahasa Indonesia
  bool notificationEnabled = true;

  // =====================
  // Aircraft Seat Configuration
  // =====================
  final Map<String, SeatConfig> _seatConfig = {
    'GA001': const SeatConfig(economy: 150, premium: 40, business: 16),
    'BA002': const SeatConfig(economy: 140, premium: 32, business: 12),
    'LA003': const SeatConfig(economy: 180, premium: 36, business: 16),
    'GA010': const SeatConfig(economy: 120, premium: 24, business: 8),
    'CT011': const SeatConfig(economy: 160, premium: 28, business: 8),
    'BA012': const SeatConfig(economy: 130, premium: 24, business: 10),
  };

  // =====================
  // Booked Seats Tracking
  // =====================
  final Map<String, Map<CabinClass, int>> _seatBooked = {};

  // =====================
  // Constructor
  // =====================
  AppState() {
    _seedFlights();
  }

  // =====================
  // Getters
  // =====================

  /// List penerbangan yang status IDLE (belum dijadwalkan)
  List<Flight> get idleFlights =>
      flights.where((f) => f.status == FlightStatusType.idle).toList();

  /// Check apakah user adalah admin
  bool get isAdmin => userRole == 'admin';

  /// Check apakah user adalah regular user
  bool get isRegularUser => userRole == 'user';

  // =====================
  // Authentication Methods
  // =====================

  /// Login dengan Email & Password
  void loginWithEmail(String email, String password) {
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
      ),
    );

    if (user.email.isNotEmpty) {
      isLoggedIn = true;
      loginError = null;
      userName = user.fullName;
      userEmail = user.email;
      userRole = user.role;
    } else {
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

  /// Registrasi User Baru
  void registerUser(User newUser) {
    final exists = registeredUsers.any((u) => u.email == newUser.email);
    if (exists) {
      loginError = 'Email sudah terdaftar';
    } else {
      registeredUsers.add(newUser);
      loginError = null;
      isLoggedIn = true;
      userName = newUser.fullName;
      userEmail = newUser.email;
      userRole = newUser.role;
    }
    notifyListeners();
  }

  /// Login dengan Google OAuth
  void loginWithGoogle() {
    // TODO: Implementasi real OAuth dengan google_sign_in package
    // Demo mode for now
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

  /// Login dengan Facebook OAuth
  void loginWithFacebook() {
    // TODO: Implementasi real OAuth dengan flutter_facebook_sdk package
    // Demo mode for now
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

  /// Login dengan Social Provider (Google/Facebook)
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

  /// Logout User
  void logout() {
    isLoggedIn = false;
    userRole = 'user'; // Reset role to default
    connectedDeviceId = null;
    connectedDeviceName = '';
    connectedDeviceType = '';
    bookings.clear();
    notifyListeners();
  }

  /// Update Profil User
  void updateProfile({required String name, required String email}) {
    userName = name;
    userEmail = email;
    notifyListeners();
  }

  /// Update Foto Profil
  void updateProfilePhoto(String? photoPath) {
    profilePhotoAsset = photoPath;
    notifyListeners();
  }

  // =====================
  // Promo & Discount Methods
  // =====================

  /// Apply promo code dan dapatkan diskon
  void applyPromoCode(String promoCode, String discount) {
    appliedPromoCode = promoCode;
    appliedDiscount = discount;

    // Parse discount percentage dari string format
    // Format: "10%", "20%", "Rp50000", dll
    if (discount.contains('%')) {
      final percentStr = discount.replaceAll('%', '').trim();
      discountPercentage = double.tryParse(percentStr) ?? 0.0;
    } else {
      // Jika nominal rupiah, convert ke percentage (estimasi)
      discountPercentage = 10.0; // Default 10% jika format lain
    }

    notifyListeners();
  }

  /// Clear promo code yang sudah diterapkan
  void clearPromoCode() {
    appliedPromoCode = null;
    appliedDiscount = null;
    discountPercentage = 0.0;
    notifyListeners();
  }

  // =====================
  // Flight Search Methods
  // =====================

  /// Cari penerbangan berdasarkan rute, tanggal, dan jumlah penumpang
  SearchResult searchFlights({
    required String from,
    required String to,
    required DateTime date,
  }) {
    final results = flights.where((f) {
      final sameDay = f.departure.year == date.year &&
          f.departure.month == date.month &&
          f.departure.day == date.day;
      return f.from.toLowerCase() == from.toLowerCase() &&
          f.to.toLowerCase() == to.toLowerCase() &&
          sameDay;
    }).toList();

    if (results.isNotEmpty) {
      return SearchResult(
        flights: results,
        message:
            'Ditemukan ${results.length} penerbangan untuk rute $from → $to',
      );
    }

    // Jika tidak ada, cari penerbangan terdekat
    final alt = flights.where((f) {
      final nearDate = f.departure.year == date.year &&
          f.departure.month == date.month &&
          (f.departure.day - date.day).abs() <= 2;
      return f.from.toLowerCase() == from.toLowerCase() &&
          f.to.toLowerCase() == to.toLowerCase() &&
          nearDate;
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

  /// Cari penerbangan berdasarkan status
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

  // =====================
  // Booking & Seats Management
  // =====================

  /// Jumlah kursi tersedia untuk flight & cabin class tertentu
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

  /// Buat booking baru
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

  /// Batalkan booking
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

  /// Booking yang masih aktif
  List<Booking> get activeBookings => bookings
      .where((b) => b.flight.departure.isAfter(DateTime.now()))
      .toList();

  /// Booking yang sudah selesai
  List<Booking> get completedBookings => bookings
      .where((b) => b.flight.departure.isBefore(DateTime.now()))
      .toList();

  /// Booking via TPayLater
  List<Booking> get payLaterBookings =>
      bookings.where((b) => b.viaPayLater).toList();

  // =====================
  // User Settings & Account
  // =====================

  /// Set profile photo
  void setProfilePhotoAsset(String assetPath) {
    profilePhotoAsset = assetPath;
    notifyListeners();
  }

  /// Tambah payment account baru
  void addPaymentAccount(PaymentAccount acc) {
    paymentAccounts.add(acc);
    notifyListeners();
  }

  /// Set currency
  void setCurrency(String value) {
    currency = value;
    notifyListeners();
  }

  /// Set language
  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  /// Toggle notification
  void toggleNotification(bool value) {
    notificationEnabled = value;
    notifyListeners();
  }

  // =====================
  // Data Initialization
  // =====================

  /// Initialize dummy flight data
  void _seedFlights() {
    final now = DateTime.now();
    final baseDate = DateTime(now.year, now.month, now.day);

    flights = _generateFlightData(baseDate);
    _expandFlightsWithCabinClasses();
  }

  /// Generate flight data untuk seeding
  List<Flight> _generateFlightData(DateTime baseDate) {
    return [
      // Jakarta - Tokyo routes
      Flight(
        id: 'GA001',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Tokyo',
        fromAirport: 'CGK',
        toAirport: 'NRT',
        departure: baseDate.add(const Duration(hours: 7)),
        arrival: baseDate.add(const Duration(hours: 16)),
        price: BASE_PRICE_ECONOMY,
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
        price: BASE_PRICE_ECONOMY,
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
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Jakarta - Singapore routes
      Flight(
        id: 'GA010',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 2, hours: 18)),
        arrival: baseDate.add(const Duration(days: 2, hours: 20)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      Flight(
        id: 'SQ101',
        airline: 'Singapore Airlines',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 1, hours: 14)),
        arrival: baseDate.add(const Duration(days: 1, hours: 16)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA013',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'Singapore',
        fromAirport: 'CGK',
        toAirport: 'SIN',
        departure: baseDate.add(const Duration(days: 2, hours: 20)),
        arrival: baseDate.add(const Duration(days: 2, hours: 22)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      // Promo flights (IDLE status)
      Flight(
        id: 'GA020',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Surabaya',
        fromAirport: 'CGK',
        toAirport: 'SUB',
        departure: baseDate.add(const Duration(hours: 6)),
        arrival: baseDate.add(const Duration(hours: 9)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 15,
        isPromo: true,
      ),
      Flight(
        id: 'BA020',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'Bangkok',
        fromAirport: 'CGK',
        toAirport: 'BKK',
        departure: baseDate.add(const Duration(hours: 8, minutes: 30)),
        arrival: baseDate.add(const Duration(hours: 11)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 20,
        isPromo: true,
      ),
      Flight(
        id: 'LA020',
        airline: 'Lion Air',
        from: 'Jakarta',
        to: 'Medan',
        fromAirport: 'CGK',
        toAirport: 'KNO',
        departure: baseDate.add(const Duration(hours: 10)),
        arrival: baseDate.add(const Duration(hours: 12, minutes: 30)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      Flight(
        id: 'SQ020',
        airline: 'Singapore Airlines',
        from: 'Jakarta',
        to: 'Denpasar',
        fromAirport: 'CGK',
        toAirport: 'DPS',
        departure: baseDate.add(const Duration(hours: 12)),
        arrival: baseDate.add(const Duration(hours: 14)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
        discountPercentage: 25,
        isPromo: true,
      ),
      Flight(
        id: 'CT020',
        airline: 'Citilink',
        from: 'Jakarta',
        to: 'Yogyakarta',
        fromAirport: 'CGK',
        toAirport: 'YIA',
        departure: baseDate.add(const Duration(hours: 15)),
        arrival: baseDate.add(const Duration(hours: 17)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
      // International flights
      Flight(
        id: 'GA002',
        airline: 'Garuda Indonesia',
        from: 'Jakarta',
        to: 'Sao Paulo',
        fromAirport: 'CGK',
        toAirport: 'GIG',
        departure: baseDate.add(const Duration(days: 1, hours: 22)),
        arrival: baseDate.add(const Duration(days: 2, hours: 14)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'BA003',
        airline: 'Batik Air',
        from: 'Jakarta',
        to: 'New York',
        fromAirport: 'CGK',
        toAirport: 'JFK',
        departure: baseDate.add(const Duration(days: 2, hours: 8)),
        arrival: baseDate.add(const Duration(days: 2, hours: 22)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
      ),
      Flight(
        id: 'LA004',
        airline: 'Lion Air',
        from: 'Jakarta',
        to: 'London',
        fromAirport: 'CGK',
        toAirport: 'LHR',
        departure: baseDate.add(const Duration(days: 5, hours: 10)),
        arrival: baseDate.add(const Duration(days: 6, hours: 0)),
        price: BASE_PRICE_ECONOMY,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.idle,
      ),
    ];
  }

  /// Expand all flights dengan 3 cabin class variants
  void _expandFlightsWithCabinClasses() {
    final expandedFlights = <Flight>[];
    for (final flight in flights) {
      expandedFlights.add(flight);
      // Add firstClass variant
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
      // Add business variant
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
}
