import 'package:flutter/material.dart';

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
