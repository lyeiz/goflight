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
  }) : dueDate = dueDate ?? DateTime(DateTime.now().year, DateTime.now().month + 1, 20);

  double get available => (limit - used).clamp(0, limit);
  double get usageRatio => limit == 0 ? 0 : (available / limit).clamp(0.0, 1.0);

  @override
  String toString() => 'PayLaterAccount(Limit: $limit, Digunakan: $used)';
}

/// Model untuk Riwayat Transaksi TPayLater (sesuai Figma TPayLater screen)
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
