import 'enums.dart';

export 'enums.dart';

/// Model untuk pengguna/user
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

  bool get isAdmin => role == 'admin';
  bool get isRegularUser => role == 'user';

  User copyWith({
    String? email,
    String? password,
    String? fullName,
    String? phone,
    String? birthDate,
    String? nationality,
    String? role,
  }) {
    return User(
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      nationality: nationality ?? this.nationality,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'fullName': fullName,
        'phone': phone,
        'birthDate': birthDate,
        'nationality': nationality,
        'role': role,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        email: json['email'] as String? ?? '',
        password: json['password'] as String? ?? '',
        fullName: json['fullName'] as String? ?? 'Pengguna',
        phone: json['phone'] as String? ?? '',
        birthDate: json['birthDate'] as String? ?? '',
        nationality: json['nationality'] as String? ?? 'Indonesia',
        role: json['role'] as String? ?? 'user',
      );
}

/// Model untuk Penerbangan
class Flight {
  final String id;
  final String airline;
  final String from;
  final String to;
  final String fromCountry;
  final String toCountry;
  final String fromAirport;
  final String toAirport;
  final DateTime departure;
  final DateTime arrival;
  final double price;
  final CabinClass cabinClass;
  final FlightStatusType status;
  final int delayMinutes;
  final double? discountPercentage;
  final bool isPromo;
  final bool isDirect;
  final String baggageInfo;
  final String gate;
  final String terminal;

  Flight({
    required this.id,
    required this.airline,
    required this.from,
    required this.to,
    this.fromCountry = 'Indonesia',
    this.toCountry = 'Jepang',
    required this.fromAirport,
    required this.toAirport,
    required this.departure,
    required this.arrival,
    required this.price,
    required this.cabinClass,
    required this.status,
    this.delayMinutes = 0,
    this.discountPercentage,
    this.isPromo = false,
    this.isDirect = true,
    this.baggageInfo = '20 kg',
    this.gate = 'G4',
    this.terminal = 'Terminal 3',
  });

  Duration get duration => arrival.difference(departure);

  double get discountedPrice {
    if (discountPercentage == null || discountPercentage == 0) {
      return price;
    }
    return price * (1 - (discountPercentage! / 100));
  }

  double get discountAmount {
    if (discountPercentage == null) return 0;
    return price - discountedPrice;
  }

  double getPriceForClass(CabinClass classType) {
    switch (classType) {
      case CabinClass.economy:
        return price;
      case CabinClass.firstClass:
        return (price * 1.65).roundToDouble();
      case CabinClass.business:
        return (price * 2.85).roundToDouble();
    }
  }

  double getDiscountedPriceForClass(CabinClass classType) {
    final basePrice = getPriceForClass(classType);
    if (discountPercentage == null || discountPercentage == 0) {
      return basePrice;
    }
    return (basePrice * (1 - (discountPercentage! / 100))).roundToDouble();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'airline': airline,
        'from': from,
        'to': to,
        'fromCountry': fromCountry,
        'toCountry': toCountry,
        'fromAirport': fromAirport,
        'toAirport': toAirport,
        'departure': departure.toIso8601String(),
        'arrival': arrival.toIso8601String(),
        'price': price,
        'cabinClass': cabinClass.index,
        'status': status.index,
        'delayMinutes': delayMinutes,
        'discountPercentage': discountPercentage,
        'isPromo': isPromo,
        'isDirect': isDirect,
        'baggageInfo': baggageInfo,
        'gate': gate,
        'terminal': terminal,
      };

  factory Flight.fromJson(Map<String, dynamic> json) => Flight(
        id: json['id'] as String? ?? 'GF-001',
        airline: json['airline'] as String? ?? 'Batik Air',
        from: json['from'] as String? ?? 'Jakarta',
        to: json['to'] as String? ?? 'Jepang',
        fromCountry: json['fromCountry'] as String? ?? 'Indonesia',
        toCountry: json['toCountry'] as String? ?? 'Jepang',
        fromAirport: json['fromAirport'] as String? ?? 'CGK',
        toAirport: json['toAirport'] as String? ?? 'NRT',
        departure: DateTime.tryParse(json['departure'] as String? ?? '') ??
            DateTime.now(),
        arrival: DateTime.tryParse(json['arrival'] as String? ?? '') ??
            DateTime.now().add(const Duration(hours: 6)),
        price: (json['price'] as num?)?.toDouble() ?? 2499000,
        cabinClass: CabinClass
            .values[(json['cabinClass'] as int? ?? 0).clamp(0, CabinClass.values.length - 1)],
        status: FlightStatusType.values[
            (json['status'] as int? ?? 1).clamp(0, FlightStatusType.values.length - 1)],
        delayMinutes: json['delayMinutes'] as int? ?? 0,
        discountPercentage: (json['discountPercentage'] as num?)?.toDouble(),
        isPromo: json['isPromo'] as bool? ?? false,
        isDirect: json['isDirect'] as bool? ?? true,
        baggageInfo: json['baggageInfo'] as String? ?? '20 kg',
        gate: json['gate'] as String? ?? 'G4',
        terminal: json['terminal'] as String? ?? 'Terminal 3',
      );

  @override
  String toString() => 'Flight($id: $airline $from -> $to, Harga: $price)';
}

/// Model untuk Pemesanan
class Booking {
  final String id;
  final Flight flight;
  final String passengerName;
  final String phone;
  final String email;
  final int passengers;
  final CabinClass cabinClass;
  final DateTime bookedAt;
  final PaymentMethod paymentMethod;
  final bool viaPayLater;
  final double totalPrice;
  final String seatNumber;
  final bool hasExtraBaggage;
  final bool hasInsurance;
  final String? promoCode;
  final double discountAmount;
  BookingStatus status;
  bool checkedIn;
  double? rating;
  String? reviewText;
  String? cancelReason;
  DateTime? cancelledAt;

  Booking({
    required this.id,
    required this.flight,
    required this.passengerName,
    required this.phone,
    this.email = '',
    required this.passengers,
    required this.cabinClass,
    required this.bookedAt,
    required this.paymentMethod,
    required this.viaPayLater,
    required this.totalPrice,
    this.seatNumber = '12A',
    this.hasExtraBaggage = false,
    this.hasInsurance = false,
    this.promoCode,
    this.discountAmount = 0,
    this.status = BookingStatus.upcoming,
    this.checkedIn = false,
    this.rating,
    this.reviewText,
    this.cancelReason,
    this.cancelledAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'flight': flight.toJson(),
        'passengerName': passengerName,
        'phone': phone,
        'email': email,
        'passengers': passengers,
        'cabinClass': cabinClass.index,
        'bookedAt': bookedAt.toIso8601String(),
        'paymentMethod': paymentMethod.index,
        'viaPayLater': viaPayLater,
        'totalPrice': totalPrice,
        'seatNumber': seatNumber,
        'hasExtraBaggage': hasExtraBaggage,
        'hasInsurance': hasInsurance,
        'promoCode': promoCode,
        'discountAmount': discountAmount,
        'status': status.index,
        'checkedIn': checkedIn,
        'rating': rating,
        'reviewText': reviewText,
        'cancelReason': cancelReason,
        'cancelledAt': cancelledAt?.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String? ?? 'GF-000',
        flight: Flight.fromJson(
          (json['flight'] as Map<String, dynamic>?) ?? const {},
        ),
        passengerName: json['passengerName'] as String? ?? 'Pengguna',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        passengers: json['passengers'] as int? ?? 1,
        cabinClass: CabinClass
            .values[(json['cabinClass'] as int? ?? 0).clamp(0, CabinClass.values.length - 1)],
        bookedAt: DateTime.tryParse(json['bookedAt'] as String? ?? '') ??
            DateTime.now(),
        paymentMethod: PaymentMethod.values[
            (json['paymentMethod'] as int? ?? 0)
                .clamp(0, PaymentMethod.values.length - 1)],
        viaPayLater: json['viaPayLater'] as bool? ?? false,
        totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
        seatNumber: json['seatNumber'] as String? ?? '12A',
        hasExtraBaggage: json['hasExtraBaggage'] as bool? ?? false,
        hasInsurance: json['hasInsurance'] as bool? ?? false,
        promoCode: json['promoCode'] as String?,
        discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
        status: BookingStatus.values[
            (json['status'] as int? ?? 0).clamp(0, BookingStatus.values.length - 1)],
        checkedIn: json['checkedIn'] as bool? ?? false,
        rating: (json['rating'] as num?)?.toDouble(),
        reviewText: json['reviewText'] as String?,
        cancelReason: json['cancelReason'] as String?,
        cancelledAt: json['cancelledAt'] != null
            ? DateTime.tryParse(json['cancelledAt'] as String)
            : null,
      );

  @override
  String toString() => 'Booking($id: $passengerName x$passengers)';
}

/// Model untuk Akun Bayar Nanti (TPayLater)
class PayLaterAccount {
  double limit;
  double used;
  DateTime dueDate;

  PayLaterAccount({
    required this.limit,
    required this.used,
    DateTime? dueDate,
  }) : dueDate =
            dueDate ?? DateTime(DateTime.now().year, DateTime.now().month + 1, 20);

  double get available => (limit - used).clamp(0, limit);
  double get usageRatio => limit == 0 ? 0 : (available / limit).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'limit': limit,
        'used': used,
        'dueDate': dueDate.toIso8601String(),
      };

  factory PayLaterAccount.fromJson(Map<String, dynamic> json) => PayLaterAccount(
        limit: (json['limit'] as num?)?.toDouble() ?? 5000000,
        used: (json['used'] as num?)?.toDouble() ?? 1500000,
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
      );

  @override
  String toString() => 'PayLaterAccount(Limit: $limit, Digunakan: $used)';
}

/// Model untuk Riwayat Transaksi TPayLater
class PayLaterTransaction {
  final String id;
  final String airline;
  final String route;
  final double amount;
  bool isPaid;
  final DateTime date;

  PayLaterTransaction({
    required this.id,
    required this.airline,
    required this.route,
    required this.amount,
    required this.isPaid,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'airline': airline,
        'route': route,
        'amount': amount,
        'isPaid': isPaid,
        'date': date.toIso8601String(),
      };

  factory PayLaterTransaction.fromJson(Map<String, dynamic> json) =>
      PayLaterTransaction(
        id: json['id'] as String? ?? 'TX-000',
        airline: json['airline'] as String? ?? 'Garuda Indonesia',
        route: json['route'] as String? ?? 'Jakarta-Singapore',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        isPaid: json['isPaid'] as bool? ?? false,
        date:
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Model untuk Tempat Populer
class PopularPlace {
  final String name;
  final String city;
  final String country;
  final String imageAsset;
  final double startingPrice;
  final double rating;
  final String description;

  const PopularPlace({
    required this.name,
    required this.city,
    required this.country,
    required this.imageAsset,
    required this.startingPrice,
    required this.rating,
    required this.description,
  });

  @override
  String toString() => 'PopularPlace($name, $country)';
}

/// Model untuk Promo Voucher
class PromoVoucher {
  final String code;
  final String title;
  final String description;
  final double discountPercent;
  final double maxDiscount;
  final String badge;

  const PromoVoucher({
    required this.code,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.maxDiscount,
    required this.badge,
  });
}

/// Model untuk Konfigurasi Kursi
class SeatConfig {
  final int economy;
  final int premium;
  final int business;

  const SeatConfig({
    this.economy = 120,
    this.premium = 32,
    this.business = 12,
  });

  int get totalSeats => economy + premium + business;
}

/// Model untuk Akun Pembayaran Tersimpan
class PaymentAccount {
  final String id;
  final String label;
  final String maskedNumber;
  final String type; // 'Visa', 'Mastercard', 'GoPay', 'OVO', 'BCA VA'
  final bool isDefault;

  const PaymentAccount({
    required this.id,
    required this.label,
    required this.maskedNumber,
    required this.type,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'maskedNumber': maskedNumber,
        'type': type,
        'isDefault': isDefault,
      };

  factory PaymentAccount.fromJson(Map<String, dynamic> json) => PaymentAccount(
        id: json['id'] as String? ?? 'pm_0',
        label: json['label'] as String? ?? 'Card',
        maskedNumber: json['maskedNumber'] as String? ?? '•••• 0000',
        type: json['type'] as String? ?? 'Visa',
        isDefault: json['isDefault'] as bool? ?? false,
      );

  @override
  String toString() => 'PaymentAccount($type: $label)';
}

/// Model untuk Hasil Pencarian
class SearchResult {
  final List<Flight> flights;
  final String message;

  const SearchResult({
    required this.flights,
    required this.message,
  });

  @override
  String toString() => 'SearchResult(${flights.length} flights found)';
}
