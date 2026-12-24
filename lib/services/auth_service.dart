import '../models/models.dart';

class SocialUser {
  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String provider; // 'google' atau 'facebook'

  const SocialUser({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.provider,
  });

  User toAppUser({required String password}) {
    return User(
      email: email ?? '$provider-$id@goflight.com',
      password: password,
      fullName: displayName ?? 'Pengguna',
      phone: '',
      birthDate: '',
      nationality: 'Indonesia',
    );
  }
}

/// Service ringan untuk simulasi token OAuth sosial media (tanpa overhead log)
class AuthService {
  static final AuthService _instance = AuthService._internal();
  final Map<String, String> _tokens = {};
  final Map<String, String> _preferences = {};

  factory AuthService() => _instance;

  AuthService._internal();

  Future<void> initialize() async {}

  Future<SocialUser?> signInWithGoogle({String? email}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final socialUser = SocialUser(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      email: email ?? 'user.google@gmail.com',
      displayName: 'Google User',
      provider: 'google',
    );
    _tokens['google_access_token'] = 'google_token_${socialUser.id}';
    _preferences['last_google_id'] = socialUser.id;
    return socialUser;
  }

  Future<void> signOutGoogle() async {
    _tokens.remove('google_access_token');
    _preferences.remove('last_google_id');
  }

  Future<bool> isSignedInGoogle() async =>
      _tokens.containsKey('google_access_token');

  Future<SocialUser?> signInWithFacebook({String? email}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final socialUser = SocialUser(
      id: 'facebook_${DateTime.now().millisecondsSinceEpoch}',
      email: email ?? 'user.facebook@facebook.com',
      displayName: 'Facebook User',
      provider: 'facebook',
    );
    _tokens['facebook_access_token'] = 'facebook_token_${socialUser.id}';
    _preferences['last_facebook_user_id'] = socialUser.id;
    return socialUser;
  }

  Future<void> signOutFacebook() async {
    _tokens.remove('facebook_access_token');
    _preferences.remove('last_facebook_user_id');
  }

  Future<bool> isSignedInFacebook() async =>
      _tokens.containsKey('facebook_access_token');

  Future<void> clearAllTokens() async => _tokens.clear();

  Future<void> saveLoginPreference(String provider) async {
    _preferences['last_login_provider'] = provider;
  }

  Future<String?> getLoginPreference() async =>
      _preferences['last_login_provider'];
}
