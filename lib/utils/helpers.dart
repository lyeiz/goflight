import '../models/enums.dart';

/// Helper formatting tanggal, waktu, mata uang, dan label Go Flight

const List<String> _indonesianDays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _indonesianMonths = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// Contoh: "Minggu 20 Juli 2025" (sesuai Figma)
String formatIndonesianFullDate(DateTime date) {
  final dayName = _indonesianDays[date.weekday - 1];
  final monthName = _indonesianMonths[date.month - 1];
  return '$dayName ${date.day} $monthName ${date.year}';
}

/// Contoh: "Minggu 20 Juli"
String formatIndonesianShortDate(DateTime date) {
  final dayName = _indonesianDays[date.weekday - 1];
  final monthName = _indonesianMonths[date.month - 1];
  return '$dayName ${date.day} $monthName';
}

/// Contoh: "20 Juli 2025"
String formatDayMonthYear(DateTime date) {
  final monthName = _indonesianMonths[date.month - 1];
  return '${date.day} $monthName ${date.year}';
}

/// Contoh: "Juli 2025"
String formatMonthYear(DateTime date) {
  return '${_indonesianMonths[date.month - 1]} ${date.year}';
}

/// Contoh: "Minggu"
String formatIndonesianDayName(DateTime date) {
  return _indonesianDays[date.weekday - 1];
}

/// Contoh: "20-07-2025"
String formatDate(DateTime d) => '${_two(d.day)}-${_two(d.month)}-${d.year}';

/// Contoh: "07.00" (sesuai Figma)
String formatTimeDot(DateTime d) => '${_two(d.hour)}.${_two(d.minute)}';

/// Contoh: "07:00"
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// Format durasi contoh: "9j 00m" atau "1j 55m"
String formatDuration(Duration d) {
  final hours = d.inHours;
  final mins = d.inMinutes % 60;
  if (mins == 0) return '${hours}j';
  return '${hours}j ${mins}m';
}

/// Format angka dengan pemisah titik ribuan: 2499000 -> "2.499.000"
String formatThousands(num value) {
  final intVal = value.round().abs();
  final s = intVal.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final idxFromEnd = s.length - i;
    buf.write(s[i]);
    if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
      buf.write('.');
    }
  }
  return value < 0 ? '-${buf.toString()}' : buf.toString();
}

/// Format mata uang sesuai setting mata uang user
String formatCurrency(
  double amountIdr, {
  String currency = 'Rupiah Indonesia',
  bool withDecimals = false,
}) {
  switch (currency) {
    case 'US Dollar (USD)':
      final usd = amountIdr / 16000;
      return '\$${usd.toStringAsFixed(2)}';
    case 'Singapore Dollar (SGD)':
      final sgd = amountIdr / 12000;
      return 'S\$${sgd.toStringAsFixed(2)}';
    case 'Japanese Yen (JPY)':
      final jpy = (amountIdr / 105).round();
      return '¥${formatThousands(jpy)}';
    default:
      final formatted = formatThousands(amountIdr);
      return withDecimals ? 'Rp $formatted,00' : 'Rp $formatted';
  }
}

/// Format harga tiket gaya Figma: "2.499.000,00/org"
String formatFlightListPrice(
  double amountIdr, {
  String currency = 'Rupiah Indonesia',
}) {
  if (currency != 'Rupiah Indonesia') {
    return '${formatCurrency(amountIdr, currency: currency)}/org';
  }
  return '${formatThousands(amountIdr)},00/org';
}

/// Label kelas penerbangan (sesuai Figma: Ekonomi, Ekonomi Premium, Bisnis)
String cabinClassLabel(CabinClass c) {
  switch (c) {
    case CabinClass.economy:
      return 'Ekonomi';
    case CabinClass.firstClass:
      return 'Ekonomi Premium';
    case CabinClass.business:
      return 'Bisnis';
  }
}

/// Label pendek kelas di Search card
String cabinClassShortLabel(CabinClass c) {
  switch (c) {
    case CabinClass.economy:
      return 'Ekonomi';
    case CabinClass.firstClass:
      return 'Premium';
    case CabinClass.business:
      return 'Bisnis';
  }
}

/// Label metode pembayaran
String paymentMethodLabel(PaymentMethod m) {
  switch (m) {
    case PaymentMethod.visa:
      return 'Visa';
    case PaymentMethod.masterCard:
      return 'Mastercard';
    case PaymentMethod.atm:
      return 'Transfer Bank / VA';
    case PaymentMethod.qris:
      return 'QRIS';
    case PaymentMethod.eWallet:
      return 'E-Wallet (GoPay / OVO)';
    case PaymentMethod.payLater:
      return 'TPayLater';
  }
}

/// Asset logo maskapai jika tersedia di assets/
String? airlineLogoAsset(String airline) {
  final lower = airline.toLowerCase();
  if (lower.contains('garuda')) return 'assets/airline_garuda.png';
  if (lower.contains('batik')) return 'assets/airline_batik.png';
  if (lower.contains('lion')) return 'assets/airline_lion.png';
  return null;
}

/// Label status penerbangan
String flightStatusLabel(FlightStatusType status, {int delayMinutes = 15}) {
  switch (status) {
    case FlightStatusType.onTime:
      return 'On Time';
    case FlightStatusType.delayed:
      return 'Delayed\n${delayMinutes > 0 ? delayMinutes : 15} Min';
    case FlightStatusType.cancelled:
      return 'Cancelled';
    case FlightStatusType.idle:
      return 'Scheduled';
  }
}
