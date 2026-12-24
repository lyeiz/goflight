/// Utility functions untuk formatting data

import 'package:intl/intl.dart';

/// Format angka sebagai mata uang IDR
String formatCurrency(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

/// Format harga dengan format ringkas (misal: 5,0 M untuk 5 juta)
String formatPrice(double price) {
  if (price >= 1000000) {
    if (price % 1000000 == 0) {
      return '${(price / 1000000).toStringAsFixed(0)} M';
    }
    return '${(price / 1000000).toStringAsFixed(1)} M';
  } else if (price >= 1000) {
    return '${(price / 1000).toStringAsFixed(1)} K';
  }
  return price.toStringAsFixed(0);
}

/// Format tanggal ke format Indonesia
String formatDate(DateTime dateTime) {
  final months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
}

/// Format tanggal panjang (misal: Senin, 15 Desember 2025)
String formatDateLong(DateTime dateTime) {
  final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  final months = [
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
    'Desember'
  ];
  return '${days[dateTime.weekday - 1]}, ${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
}

/// Format waktu ke format jam:menit
String formatTime(DateTime dateTime) {
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Format durasi penerbangan (misal: 2h 30m)
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  if (hours > 0) {
    return '${hours}h ${minutes}m';
  }
  return '${minutes}m';
}

/// Format dua digit dengan zero padding
String two(int value) {
  return value.toString().padLeft(2, '0');
}

/// Format nomor telepon (remove spaces, etc)
String formatPhoneNumber(String phone) {
  // Remove semua karakter yang bukan angka
  final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
  return cleaned;
}

/// Cek apakah nomor telepon Indonesia valid
bool isValidIndonesianPhone(String phone) {
  final cleaned = formatPhoneNumber(phone);
  // Harus mulai dengan +62 atau 0, panjang 10-13 digit
  if (cleaned.startsWith('+62')) {
    return cleaned.length >= 11 && cleaned.length <= 15;
  } else if (cleaned.startsWith('0')) {
    return cleaned.length >= 10 && cleaned.length <= 12;
  }
  return false;
}

/// Format nama untuk ditampilkan (capitalize first letter)
String formatName(String name) {
  if (name.isEmpty) return '';
  final parts = name.split(' ');
  return parts
      .map((part) => part.isEmpty
          ? ''
          : part[0].toUpperCase() + part.substring(1).toLowerCase())
      .join(' ');
}
