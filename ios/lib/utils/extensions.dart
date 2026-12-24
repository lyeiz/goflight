/// Extension methods untuk berbagai tipe data

import 'package:flutter/material.dart';

/// Extensions untuk BuildContext
extension BuildContextExtensions on BuildContext {
  /// Ambil theme dari context
  ThemeData get theme => Theme.of(this);

  /// Ambil text theme dari context
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Ambil color scheme dari context
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Ambil media query dari context
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Ambil ukuran layar
  Size get screenSize => mediaQuery.size;

  /// Ambil tinggi layar
  double get screenHeight => screenSize.height;

  /// Ambil lebar layar
  double get screenWidth => screenSize.width;

  /// Cek apakah mode portrait
  bool get isPortrait => mediaQuery.orientation == Orientation.portrait;

  /// Cek apakah mode landscape
  bool get isLandscape => mediaQuery.orientation == Orientation.landscape;

  /// Ambil padding dari safe area
  EdgeInsets get padding => mediaQuery.padding;

  /// Ambil view insets (keyboard height)
  EdgeInsets get viewInsets => mediaQuery.viewInsets;

  /// Cek apakah keyboard terbuka
  bool get isKeyboardOpen => viewInsets.bottom > 0;

  /// Pop dari navigasi
  void pop<T extends Object?>([T? result]) {
    Navigator.pop(this, result);
  }

  /// Push ke halaman baru
  Future<T?> push<T extends Object?>(Route<T> route) {
    return Navigator.push(this, route);
  }

  /// Replace dengan halaman baru
  Future<T?> pushReplacement<T extends Object?>(Route<T> route) {
    return Navigator.pushReplacement(this, route);
  }

  /// Tampilkan snackbar
  void showSnackBar(String message,
      {Duration duration = const Duration(seconds: 2),
      Color bgColor = Colors.black87}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        backgroundColor: bgColor,
      ),
    );
  }

  /// Tampilkan error snackbar
  void showErrorSnackBar(String message) {
    showSnackBar(message, bgColor: Colors.red);
  }

  /// Tampilkan success snackbar
  void showSuccessSnackBar(String message) {
    showSnackBar(message, bgColor: Colors.green);
  }

  /// Tampilkan loading dialog
  Future<T?> showLoadingDialog<T>({String message = 'Loading...'}) {
    return showDialog<T>(
      context: this,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }

  /// Tampilkan alert dialog
  Future<bool?> showAlertDialog({
    required String title,
    required String message,
    String positiveButtonText = 'OK',
    String? negativeButtonText,
  }) {
    return showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (negativeButtonText != null)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(negativeButtonText),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(positiveButtonText),
          ),
        ],
      ),
    );
  }
}

/// Extensions untuk String
extension StringExtensions on String {
  /// Cek apakah string kosong atau whitespace
  bool get isEmptyOrNull => isEmpty || trim().isEmpty;

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return '';
    return this[0].toUpperCase() + substring(1);
  }

  /// Capitalize setiap kata
  String get capitalizeWords {
    if (isEmpty) return '';
    return split(' ').map((e) => e.capitalize).join(' ');
  }

  /// Reverse string
  String get reverse => split('').reversed.join('');

  /// Cek apakah string mengandung huruf kecil
  bool get hasLowerCase => contains(RegExp(r'[a-z]'));

  /// Cek apakah string mengandung huruf besar
  bool get hasUpperCase => contains(RegExp(r'[A-Z]'));

  /// Cek apakah string mengandung angka
  bool get hasDigits => contains(RegExp(r'[0-9]'));

  /// Hapus whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Truncate string dengan ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - 3)}...';
  }
}

/// Extensions untuk List
extension ListExtensions<T> on List<T> {
  /// Cek apakah list kosong
  bool get isEmptyOrNull => isEmpty;

  /// Cek apakah list tidak kosong
  bool get isNotEmptyOrNull => isNotEmpty;

  /// Ambil element pertama atau null
  T? get firstOrNull => isNotEmpty ? first : null;

  /// Ambil element terakhir atau null
  T? get lastOrNull => isNotEmpty ? last : null;

  /// Toggle element di list
  void toggle(T element) {
    if (contains(element)) {
      remove(element);
    } else {
      add(element);
    }
  }

  /// Swap dua element
  void swap(int index1, int index2) {
    if (index1 < length && index2 < length) {
      final temp = this[index1];
      this[index1] = this[index2];
      this[index2] = temp;
    }
  }
}

/// Extensions untuk DateTime
extension DateTimeExtensions on DateTime {
  /// Cek apakah hari ini
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Cek apakah kemarin
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Cek apakah besok
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Cek apakah di masa lalu
  bool get isPast => isBefore(DateTime.now());

  /// Cek apakah di masa depan
  bool get isFuture => isAfter(DateTime.now());

  /// Ambil awal hari
  DateTime get startOfDay => DateTime(year, month, day);

  /// Ambil akhir hari
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Selisih hari dengan hari lain
  int dayDifference(DateTime other) {
    final diff = difference(other);
    return diff.inDays;
  }
}

/// Extensions untuk double
extension DoubleExtensions on double {
  /// Round ke n desimal
  double roundToDecimals(int decimals) {
    final factor = 10.0 * decimals;
    return (this * factor).round() / factor;
  }

  /// Convert ke percentage string
  String toPercentageString({int decimals = 2}) {
    return '${roundToDecimals(decimals) * 100}%';
  }
}

/// Extensions untuk int
extension IntExtensions on int {
  /// Cek apakah genap
  bool get isEven => this % 2 == 0;

  /// Cek apakah ganjil
  bool get isOdd => this % 2 != 0;

  /// Convert ke ordinal (1st, 2nd, 3rd, etc)
  String toOrdinal() {
    if (this >= 11 && this <= 13) return '${this}th';
    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }
}

/// Extensions untuk Widget
extension WidgetExtensions on Widget {
  /// Add padding ke widget
  Widget withPadding(EdgeInsets padding) {
    return Padding(padding: padding, child: this);
  }

  /// Add padding equal di semua sisi
  Widget withPaddingAll(double padding) {
    return Padding(padding: EdgeInsets.all(padding), child: this);
  }

  /// Add symmetric padding
  Widget withSymmetricPadding({double horizontal = 0, double vertical = 0}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      child: this,
    );
  }

  /// Add center
  Widget withCenter() {
    return Center(child: this);
  }

  /// Add expanded
  Widget withExpanded({int flex = 1}) {
    return Expanded(flex: flex, child: this);
  }
}
