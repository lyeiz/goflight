import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/airport_database.dart';
import '../database/constants.dart';
import '../models/models.dart';

/// Manager utama state aplikasi Go Flight
class AppState extends ChangeNotifier {
  // =====================
  // User Authentication & Profile
  // =====================
  bool isLoggedIn = false;
  bool hasSeenPromoPopup = false;
  String? loginError;
  String userName = 'Pengguna';
  String userEmail = '';
  String userPhone = '0821-0000-0000';
  String userPassword = '';
  String userRole = 'user';
  String? profilePhotoAsset;
  String currentLoginProvider = 'email'; // 'google', 'facebook', 'email'

  // =====================
  // TPayLater Account & History
  // =====================
  PayLaterAccount payLater = PayLaterAccount(
    limit: 5000000,
    used: 1500000,
    dueDate: DateTime(2026, 1, 20),
  );

  List<PayLaterTransaction> payLaterTransactions = [];

  // =====================
  // Flights, Bookings, Payments, Users
  // =====================
  List<Flight> flights = [];
  List<Booking> bookings = [];
  List<PaymentAccount> paymentAccounts = [];
  List<User> registeredUsers = [];
  final Set<String> flightReminders = {};

  // =====================
  // Promo & Discount
  // =====================
  PromoVoucher? activePromo;
  String? appliedPromoCode;
  String? appliedDiscount;
  double discountPercentage = 0.0;

  // =====================
  // Settings
  // =====================
  String currency = 'Rupiah Indonesia';
  String language = 'Indonesia';
  bool notificationEnabled = true;
  bool promoNotificationEnabled = true;
  bool flightAlertEnabled = true;

  // =====================
  // Seat Availability Tracking
  // =====================
  final Map<String, Map<CabinClass, int>> _seatBooked = {};

  AppState() {
    _seedInitialData();
    _loadPersistedSession();
  }

  // =====================
  // Persistence (SharedPreferences)
  // =====================
  Future<void> _loadPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLoggedIn = prefs.getBool('is_logged_in') ?? false;
      currency = prefs.getString('currency') ?? 'Rupiah Indonesia';
      language = prefs.getString('language') ?? 'Indonesia';
      notificationEnabled = prefs.getBool('notification_enabled') ?? true;

      if (savedLoggedIn) {
        isLoggedIn = true;
        userName = prefs.getString('user_name') ?? 'Pengguna';
        userEmail = prefs.getString('user_email') ?? 'demo@goflight.com';
        userPhone = prefs.getString('user_phone') ?? '0821-0000-0000';
        currentLoginProvider = prefs.getString('login_provider') ?? 'email';
        profilePhotoAsset = prefs.getString('profile_photo');
      }
      notifyListeners();
    } catch (_) {
      // Ignore storage errors on unsupported platforms/tests
    }
  }

  Future<void> _savePersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', isLoggedIn);
      await prefs.setString('user_name', userName);
      await prefs.setString('user_email', userEmail);
      await prefs.setString('user_phone', userPhone);
      await prefs.setString('login_provider', currentLoginProvider);
      if (profilePhotoAsset != null) {
        await prefs.setString('profile_photo', profilePhotoAsset!);
      }
      await prefs.setString('currency', currency);
      await prefs.setString('language', language);
      await prefs.setBool('notification_enabled', notificationEnabled);
    } catch (_) {
      // Ignore storage errors
    }
  }

  // =====================
  // Getters
  // =====================
  bool get isAdmin => userRole == 'admin';
  bool get isRegularUser => userRole == 'user';

  String get loginProviderLabel {
    switch (currentLoginProvider) {
      case 'google':
        return 'Masuk dengan Google';
      case 'facebook':
        return 'Masuk dengan Facebook';
      default:
        return userEmail.isNotEmpty ? userEmail : 'Masuk dengan Email';
    }
  }

  List<Booking> get activeBookings =>
      bookings.where((b) => b.status == BookingStatus.upcoming).toList();

  List<Booking> get completedBookings =>
      bookings.where((b) => b.status == BookingStatus.completed).toList();

  List<Booking> get cancelledBookings =>
      bookings.where((b) => b.status == BookingStatus.cancelled).toList();

  List<Booking> get refundedBookings =>
      bookings.where((b) => b.status == BookingStatus.refunded).toList();

  List<Booking> get payLaterBookings =>
      bookings.where((b) => b.viaPayLater).toList();

  // =====================
  // Authentication Methods
  // =====================
  void clearLoginError() {
    if (loginError != null) {
      loginError = null;
      notifyListeners();
    }
  }

  bool loginWithEmail(String email, String password) {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      loginError = 'Email dan password wajib diisi';
      notifyListeners();
      return false;
    }

    if (!trimmedEmail.contains('@') || !trimmedEmail.contains('.')) {
      loginError = 'Email atau password salah';
      notifyListeners();
      return false;
    }

    final idx = registeredUsers.indexWhere(
      (u) =>
          u.email.toLowerCase() == trimmedEmail.toLowerCase() &&
          u.password == trimmedPassword,
    );

    if (idx != -1) {
      final user = registeredUsers[idx];
      isLoggedIn = true;
      loginError = null;
      userName = user.fullName;
      userEmail = user.email;
      userPhone = user.phone.isNotEmpty ? user.phone : '0821-0000-0000';
      userPassword = user.password;
      userRole = user.role;
      currentLoginProvider = 'email';
      _savePersistedSession();
      notifyListeners();
      return true;
    }

    loginError = 'Email atau password salah';
    notifyListeners();
    return false;
  }

  bool registerUser(User newUser) {
    final exists = registeredUsers.any(
      (u) => u.email.toLowerCase() == newUser.email.toLowerCase(),
    );
    if (exists) {
      loginError = 'Email sudah terdaftar. Silakan login.';
      notifyListeners();
      return false;
    }

    registeredUsers.add(newUser);
    loginError = null;
    isLoggedIn = true;
    userName = newUser.fullName;
    userEmail = newUser.email;
    userPhone = newUser.phone.isNotEmpty ? newUser.phone : '0821-0000-0000';
    userPassword = newUser.password;
    userRole = newUser.role;
    currentLoginProvider = 'email';
    _savePersistedSession();
    notifyListeners();
    return true;
  }

  void loginWithProviderEmail({
    required String email,
    required String provider,
    String? displayName,
  }) {
    final cleanEmail = email.trim().isNotEmpty
        ? email.trim()
        : (provider == 'google'
            ? 'pengguna@gmail.com'
            : 'pengguna@facebook.com');

    final derivedName = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : _nameFromEmail(cleanEmail);

    final idx = registeredUsers.indexWhere(
      (u) => u.email.toLowerCase() == cleanEmail.toLowerCase(),
    );

    if (idx == -1) {
      registeredUsers.add(
        User(
          email: cleanEmail,
          password: '${provider}_oauth',
          fullName: derivedName,
          phone: '0821-0000-0000',
          birthDate: '',
          nationality: 'Indonesia',
        ),
      );
    }

    isLoggedIn = true;
    loginError = null;
    userName = idx != -1 ? registeredUsers[idx].fullName : derivedName;
    userEmail = cleanEmail;
    currentLoginProvider = provider;
    _savePersistedSession();
    notifyListeners();
  }

  void loginWithSocialProvider(User user, String provider, String? photoUrl) {
    loginWithProviderEmail(
      email: user.email,
      provider: provider,
      displayName: user.fullName,
    );
  }

  void logout() {
    isLoggedIn = false;
    hasSeenPromoPopup = false;
    loginError = null;
    currentLoginProvider = 'email';
    _savePersistedSession();
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    String? phone,
    String? password,
  }) {
    userName = name;
    userEmail = email;
    if (phone != null && phone.isNotEmpty) {
      userPhone = phone;
    }
    if (password != null && password.isNotEmpty) {
      userPassword = password;
    }
    _savePersistedSession();
    notifyListeners();
  }

  void setProfilePhotoAsset(String? photoPath) {
    profilePhotoAsset = photoPath;
    _savePersistedSession();
    notifyListeners();
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
    if (local.isEmpty) return 'Pengguna';
    return local
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  // =====================
  // Promo & Voucher Methods
  // =====================
  void markPromoPopupSeen() {
    hasSeenPromoPopup = true;
  }

  void claimTravelSalePromo() {
    hasSeenPromoPopup = true;
    applyVoucher(AVAILABLE_PROMOS.first);
  }

  void applyVoucher(PromoVoucher voucher) {
    activePromo = voucher;
    appliedPromoCode = voucher.code;
    appliedDiscount = '${voucher.discountPercent.toStringAsFixed(0)}%';
    discountPercentage = voucher.discountPercent;
    notifyListeners();
  }

  bool applyPromoCodeString(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    for (final v in AVAILABLE_PROMOS) {
      if (v.code.toUpperCase() == code) {
        applyVoucher(v);
        return true;
      }
    }
    return false;
  }

  void clearPromoCode() {
    activePromo = null;
    appliedPromoCode = null;
    appliedDiscount = null;
    discountPercentage = 0.0;
    notifyListeners();
  }

  double calculatePromoDiscount(double subtotal) {
    if (activePromo == null) return 0;
    final raw = subtotal * (activePromo!.discountPercent / 100);
    return raw > activePromo!.maxDiscount ? activePromo!.maxDiscount : raw;
  }

  // =====================
  // Flight Search & Status (Dynamic Traveloka Engine!)
  // =====================

  /// Cari penerbangan untuk rute & tanggal APAPUN secara realistis
  SearchResult searchFlights({
    required String from,
    required String to,
    required DateTime date,
    CabinClass cabinClass = CabinClass.economy,
  }) {
    final origin = findDestination(from);
    final dest = findDestination(to);
    final normalizedDate = DateTime(date.year, date.month, date.day);

    // Hitung durasi & harga realistis berdasarkan rute
    final bool isDomesticRoute = origin.isDomestic && dest.isDomestic;
    final int baseMinutes = isDomesticRoute
        ? ((origin.baseFlightMinutes + dest.baseFlightMinutes) ~/ 2).clamp(65, 210)
        : dest.baseFlightMinutes.clamp(110, 960);

    final double baseEcoPrice = isDomesticRoute
        ? ((origin.baseEconomyPrice + dest.baseEconomyPrice) / 2).roundToDouble()
        : dest.baseEconomyPrice;

    final String fromLabel = from == 'Indonesia' ? 'Jakarta' : from;
    final String toLabel = to;

    // 5 jadwal realistis untuk setiap pencarian (Garuda, Batik Air, Lion Air, Citilink, Singapore Airlines)
    final generated = <Flight>[
      Flight(
        id: 'GA-${origin.code}${dest.code}-060',
        airline: 'Garuda Indonesia',
        from: fromLabel,
        to: toLabel,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: normalizedDate.add(const Duration(hours: 6, minutes: 0)),
        arrival: normalizedDate
            .add(Duration(hours: 6, minutes: baseMinutes)),
        price: (baseEcoPrice * 1.28).roundToDouble(),
        cabinClass: cabinClass,
        status: FlightStatusType.onTime,
        baggageInfo: '30 kg',
        gate: 'G4',
        terminal: 'Terminal 3',
      ),
      Flight(
        id: 'ID-${origin.code}${dest.code}-070',
        airline: 'Batik Air',
        from: fromLabel,
        to: toLabel,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: normalizedDate.add(const Duration(hours: 7, minutes: 0)),
        arrival: normalizedDate
            .add(Duration(hours: 7, minutes: baseMinutes + 15)),
        price: baseEcoPrice,
        cabinClass: cabinClass,
        status: FlightStatusType.onTime,
        isPromo: true,
        discountPercentage: 10,
        baggageInfo: '20 kg',
        gate: 'F2',
        terminal: 'Terminal 2E',
      ),
      Flight(
        id: 'JT-${origin.code}${dest.code}-093',
        airline: 'Lion Air',
        from: fromLabel,
        to: toLabel,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: normalizedDate.add(const Duration(hours: 9, minutes: 30)),
        arrival: normalizedDate
            .add(Duration(hours: 9, minutes: 30 + baseMinutes + 20)),
        price: (baseEcoPrice * 1.12).roundToDouble(),
        cabinClass: cabinClass,
        status: FlightStatusType.onTime,
        baggageInfo: '20 kg',
        gate: 'A7',
        terminal: 'Terminal 1A',
      ),
      Flight(
        id: 'QG-${origin.code}${dest.code}-131',
        airline: 'Citilink',
        from: fromLabel,
        to: toLabel,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: normalizedDate.add(const Duration(hours: 13, minutes: 15)),
        arrival: normalizedDate
            .add(Duration(hours: 13, minutes: 15 + baseMinutes + 10)),
        price: (baseEcoPrice * 0.94).roundToDouble(),
        cabinClass: cabinClass,
        status: FlightStatusType.onTime,
        isPromo: true,
        discountPercentage: 15,
        baggageInfo: '20 kg',
        gate: 'E5',
        terminal: 'Terminal 3',
      ),
      Flight(
        id: 'SQ-${origin.code}${dest.code}-184',
        airline: 'Singapore Airlines',
        from: fromLabel,
        to: toLabel,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: normalizedDate.add(const Duration(hours: 18, minutes: 45)),
        arrival: normalizedDate
            .add(Duration(hours: 18, minutes: 45 + baseMinutes + 45)),
        price: (baseEcoPrice * 1.42).roundToDouble(),
        cabinClass: cabinClass,
        status: FlightStatusType.onTime,
        isDirect: !isDomesticRoute ? false : true,
        baggageInfo: '35 kg',
        gate: 'G11',
        terminal: 'Terminal 3',
      ),
    ];

    return SearchResult(
      flights: generated,
      message: 'Ditemukan ${generated.length} penerbangan untuk rute $fromLabel → $toLabel',
    );
  }

  /// Cari status penerbangan real-time (sesuai desain Flight Status: On Time, Delayed 15 Min, Cancelled)
  List<Flight> searchStatus({
    required String from,
    required String to,
    required DateTime date,
  }) {
    final origin = findDestination(from);
    final dest = findDestination(to);
    final d = DateTime(date.year, date.month, date.day);
    final mins = dest.baseFlightMinutes;

    return [
      Flight(
        id: 'GA-874',
        airline: 'Garuda Indonesia',
        from: from,
        to: to,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: d.add(const Duration(hours: 6, minutes: 0)),
        arrival: d.add(Duration(hours: 6, minutes: mins)),
        price: dest.baseEconomyPrice,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
        gate: 'G4',
        terminal: 'Terminal 3',
      ),
      Flight(
        id: 'GA-876',
        airline: 'Garuda Indonesia',
        from: from,
        to: to,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: d.add(const Duration(hours: 9, minutes: 30)),
        arrival: d.add(Duration(hours: 9, minutes: 30 + mins)),
        price: dest.baseEconomyPrice,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.delayed,
        delayMinutes: 15,
        gate: 'G7',
        terminal: 'Terminal 3',
      ),
      Flight(
        id: 'GA-880',
        airline: 'Garuda Indonesia',
        from: from,
        to: to,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: d.add(const Duration(hours: 14, minutes: 15)),
        arrival: d.add(Duration(hours: 14, minutes: 15 + mins)),
        price: dest.baseEconomyPrice,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.cancelled,
        gate: '-',
        terminal: 'Terminal 3',
      ),
      Flight(
        id: 'ID-7102',
        airline: 'Batik Air',
        from: from,
        to: to,
        fromCountry: origin.country,
        toCountry: dest.country,
        fromAirport: origin.code,
        toAirport: dest.code,
        departure: d.add(const Duration(hours: 7, minutes: 0)),
        arrival: d.add(Duration(hours: 7, minutes: mins + 15)),
        price: dest.baseEconomyPrice,
        cabinClass: CabinClass.economy,
        status: FlightStatusType.onTime,
        gate: 'F2',
        terminal: 'Terminal 2E',
      ),
    ];
  }

  bool toggleFlightReminder(String key) {
    if (flightReminders.contains(key)) {
      flightReminders.remove(key);
      notifyListeners();
      return false;
    } else {
      flightReminders.add(key);
      notifyListeners();
      return true;
    }
  }

  // =====================
  // Booking & Seats Management
  // =====================
  int seatsAvailable(Flight f, CabinClass cabin) {
    const cfg = SeatConfig();
    final bookedForFlight = _seatBooked[f.id] ?? {};
    final booked = bookedForFlight[cabin] ?? 0;

    switch (cabin) {
      case CabinClass.economy:
        return cfg.economy - booked;
      case CabinClass.firstClass:
        return cfg.premium - booked;
      case CabinClass.business:
        return cfg.business - booked;
    }
  }

  Booking? createBooking({
    required Flight flight,
    required String name,
    required String phone,
    String email = '',
    required int passengers,
    required CabinClass cabinClass,
    required PaymentMethod method,
    required bool viaPayLater,
    required double finalTotalPrice,
    String seatNumber = '12A',
    bool hasExtraBaggage = false,
    bool hasInsurance = false,
    String? promoCode,
    double discountAmount = 0,
  }) {
    final available = seatsAvailable(flight, cabinClass);
    if (available < passengers) return null;

    if (viaPayLater) {
      if (payLater.available < finalTotalPrice) {
        return null;
      }
      payLater.used += finalTotalPrice;
    }

    final code =
        'GF-${flight.fromAirport}${flight.toAirport}-${DateTime.now().millisecondsSinceEpoch % 100000}';

    final bookedMap = _seatBooked[flight.id] ?? {};
    bookedMap[cabinClass] = (bookedMap[cabinClass] ?? 0) + passengers;
    _seatBooked[flight.id] = bookedMap;

    final booking = Booking(
      id: code,
      flight: flight,
      passengerName: name,
      phone: phone,
      email: email.isNotEmpty ? email : userEmail,
      passengers: passengers,
      cabinClass: cabinClass,
      bookedAt: DateTime.now(),
      paymentMethod: method,
      viaPayLater: viaPayLater,
      totalPrice: finalTotalPrice,
      seatNumber: seatNumber,
      hasExtraBaggage: hasExtraBaggage,
      hasInsurance: hasInsurance,
      promoCode: promoCode,
      discountAmount: discountAmount,
      status: BookingStatus.upcoming,
    );

    bookings.insert(0, booking);

    if (viaPayLater) {
      payLaterTransactions.insert(
        0,
        PayLaterTransaction(
          id: code,
          airline: flight.airline,
          route: '${flight.from}-${flight.to}',
          amount: finalTotalPrice,
          isPaid: false,
          date: DateTime.now(),
        ),
      );
    }

    notifyListeners();
    return booking;
  }

  void checkInBooking(String bookingId) {
    final idx = bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      bookings[idx].checkedIn = true;
      notifyListeners();
    }
  }

  void cancelBooking(String bookingId, {String reason = 'Perubahan rencana'}) {
    final idx = bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final booking = bookings[idx];
      booking.status = BookingStatus.cancelled;
      booking.cancelReason = reason;
      booking.cancelledAt = DateTime.now();

      final bookedMap = _seatBooked[booking.flight.id] ?? {};
      final current = bookedMap[booking.cabinClass] ?? 0;
      bookedMap[booking.cabinClass] =
          (current - booking.passengers).clamp(0, 999);
      _seatBooked[booking.flight.id] = bookedMap;

      notifyListeners();
    }
  }

  void requestRefund(String bookingId) {
    final idx = bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final booking = bookings[idx];
      booking.status = BookingStatus.refunded;
      if (booking.viaPayLater) {
        payLater.used = (payLater.used - booking.totalPrice).clamp(0, payLater.limit);
      }
      notifyListeners();
    }
  }

  void submitReview(String bookingId, double rating, String reviewText) {
    final idx = bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      bookings[idx].rating = rating;
      bookings[idx].reviewText = reviewText;
      notifyListeners();
    }
  }

  // =====================
  // TPayLater Actions
  // =====================
  void payPayLaterBill(double amount) {
    payLater.used = (payLater.used - amount).clamp(0, payLater.limit);
    if (payLater.used == 0) {
      for (final tx in payLaterTransactions) {
        tx.isPaid = true;
      }
    } else {
      double remaining = amount;
      for (final tx in payLaterTransactions.where((t) => !t.isPaid)) {
        if (remaining >= tx.amount) {
          tx.isPaid = true;
          remaining -= tx.amount;
        }
      }
    }
    notifyListeners();
  }

  void requestLimitIncrease(double newLimit) {
    if (newLimit > payLater.limit) {
      payLater.limit = newLimit;
      notifyListeners();
    }
  }

  // =====================
  // Saved Payment Accounts
  // =====================
  void addPaymentAccount(PaymentAccount acc) {
    paymentAccounts.add(acc);
    notifyListeners();
  }

  void removePaymentAccount(String id) {
    paymentAccounts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // =====================
  // Settings Methods
  // =====================
  void setCurrency(String value) {
    currency = value;
    _savePersistedSession();
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    _savePersistedSession();
    notifyListeners();
  }

  void toggleNotification(bool value) {
    notificationEnabled = value;
    _savePersistedSession();
    notifyListeners();
  }

  void togglePromoNotification(bool value) {
    promoNotificationEnabled = value;
    notifyListeners();
  }

  void toggleFlightAlert(bool value) {
    flightAlertEnabled = value;
    notifyListeners();
  }

  // =====================
  // Seed Demo Data (matching Figma screens)
  // =====================
  void _seedInitialData() {
    registeredUsers = [
      const User(
        email: 'demo@goflight.com',
        password: 'password123',
        fullName: 'Lyrrad',
        phone: '0821-0000-0000',
        birthDate: '2000-05-12',
        nationality: 'Indonesia',
      ),
      const User(
        email: 'user@gmail.com',
        password: '123456',
        fullName: 'Pengguna',
        phone: '0821-0000-0000',
        birthDate: '1999-08-17',
        nationality: 'Indonesia',
      ),
    ];

    paymentAccounts = [
      const PaymentAccount(
        id: 'pm_visa_1',
        label: 'Visa Platinum',
        maskedNumber: '•••• •••• •••• 4242',
        type: 'Visa',
        isDefault: true,
      ),
      const PaymentAccount(
        id: 'pm_mc_1',
        label: 'Mastercard Debit',
        maskedNumber: '•••• •••• •••• 8819',
        type: 'Mastercard',
      ),
    ];

    // Seed TPayLater history matching Figma TPayLater screen
    final now = DateTime.now();
    payLaterTransactions = [
      PayLaterTransaction(
        id: 'TX-001',
        airline: 'Garuda Indonesia',
        route: 'Indonesia-Singapore',
        amount: 1240000,
        isPaid: true,
        date: now.subtract(const Duration(days: 35)),
      ),
      PayLaterTransaction(
        id: 'TX-002',
        airline: 'Citilink',
        route: 'Jakarta-Kalimantan',
        amount: 786500,
        isPaid: true,
        date: now.subtract(const Duration(days: 20)),
      ),
      PayLaterTransaction(
        id: 'TX-003',
        airline: 'Batik Air',
        route: 'Manado-Kalimantan',
        amount: 1210000,
        isPaid: false,
        date: now.subtract(const Duration(days: 5)),
      ),
    ];

    // Seed sample upcoming & completed bookings so My Trips is immediately alive
    final upcomingDate = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 7, hours: 7));
    final pastDate = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 14, hours: -8));

    bookings = [
      Booking(
        id: 'GF-CGKNRT-20725',
        flight: Flight(
          id: 'ID-7102',
          airline: 'Batik Air',
          from: 'Jakarta',
          to: 'Jepang',
          fromCountry: 'Indonesia',
          toCountry: 'Jepang',
          fromAirport: 'CGK',
          toAirport: 'NRT',
          departure: upcomingDate,
          arrival: upcomingDate.add(const Duration(hours: 9)),
          price: 2499000,
          cabinClass: CabinClass.economy,
          status: FlightStatusType.onTime,
          gate: 'F2',
          terminal: 'Terminal 2E',
        ),
        passengerName: 'Lyrrad',
        phone: '0821-0000-0000',
        email: 'demo@goflight.com',
        passengers: 1,
        cabinClass: CabinClass.economy,
        bookedAt: now.subtract(const Duration(days: 2)),
        paymentMethod: PaymentMethod.visa,
        viaPayLater: false,
        totalPrice: 2499000,
        seatNumber: '14A',
        status: BookingStatus.upcoming,
      ),
      Booking(
        id: 'GF-CGKSIN-11024',
        flight: Flight(
          id: 'GA-824',
          airline: 'Garuda Indonesia',
          from: 'Jakarta',
          to: 'Singapore',
          fromCountry: 'Indonesia',
          toCountry: 'Singapore',
          fromAirport: 'CGK',
          toAirport: 'SIN',
          departure: pastDate,
          arrival: pastDate.add(const Duration(hours: 1, minutes: 50)),
          price: 1240000,
          cabinClass: CabinClass.economy,
          status: FlightStatusType.onTime,
          gate: 'G4',
          terminal: 'Terminal 3',
        ),
        passengerName: 'Lyrrad',
        phone: '0821-0000-0000',
        email: 'demo@goflight.com',
        passengers: 1,
        cabinClass: CabinClass.economy,
        bookedAt: pastDate.subtract(const Duration(days: 5)),
        paymentMethod: PaymentMethod.payLater,
        viaPayLater: true,
        totalPrice: 1240000,
        seatNumber: '08C',
        status: BookingStatus.completed,
      ),
    ];

    flights = searchFlights(
      from: 'Jakarta',
      to: 'Jepang',
      date: now,
    ).flights;
  }
}
