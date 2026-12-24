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

  User toAppUser({
    required String password,
  }) {
    return User(
      email: email ?? '$provider-$id@goflight.com',
      password: password,
      fullName: displayName ?? 'Guest User',
      phone: '',
      birthDate: '',
      nationality: '',
    );
  }
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final Map<String, String> _tokens = {};
  final Map<String, String> _preferences = {};

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  Future<void> initialize() async {
    print('✅ AuthService initialized');
  }

  // ==================
  // GOOGLE SIGN-IN
  // ==================
  Future<SocialUser?> signInWithGoogle() async {
    try {
      print('🔐 Attempting Google Sign-In...');

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock successful response
      final socialUser = SocialUser(
        id: 'google_${DateTime.now().millisecondsSinceEpoch}',
        email: 'user.google@gmail.com',
        displayName: 'Google User',
        photoUrl: 'https://via.placeholder.com/150',
        provider: 'google',
      );

      _tokens['google_access_token'] = 'google_token_${socialUser.id}';
      _preferences['last_google_id'] = socialUser.id;

      print('✅ Google Sign-In Success: ${socialUser.email}');
      return socialUser;
    } catch (e) {
      print('❌ Google Sign-In Error: $e');
      return null;
    }
  }

  Future<void> signOutGoogle() async {
    try {
      _tokens.remove('google_access_token');
      _preferences.remove('last_google_id');
      print('✅ Signed out from Google');
    } catch (e) {
      print('❌ Google Sign-Out Error: $e');
    }
  }

  Future<bool> isSignedInGoogle() async {
    return _tokens.containsKey('google_access_token');
  }

  // ==================
  // FACEBOOK LOGIN
  // ==================
  Future<SocialUser?> signInWithFacebook() async {
    try {
      print('🔐 Attempting Facebook Sign-In...');

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock successful response
      final socialUser = SocialUser(
        id: 'facebook_${DateTime.now().millisecondsSinceEpoch}',
        email: 'user.facebook@facebook.com',
        displayName: 'Facebook User',
        photoUrl: 'https://via.placeholder.com/150',
        provider: 'facebook',
      );

      _tokens['facebook_access_token'] = 'facebook_token_${socialUser.id}';
      _preferences['last_facebook_user_id'] = socialUser.id;

      print('✅ Facebook Sign-In Success: ${socialUser.email}');
      return socialUser;
    } catch (e) {
      print('❌ Facebook Login Error: $e');
      return null;
    }
  }

  Future<void> signOutFacebook() async {
    try {
      _tokens.remove('facebook_access_token');
      _preferences.remove('last_facebook_user_id');
      print('✅ Signed out from Facebook');
    } catch (e) {
      print('❌ Facebook Sign-Out Error: $e');
    }
  }

  Future<bool> isSignedInFacebook() async {
    return _tokens.containsKey('facebook_access_token');
  }

  // ==================
  // TOKEN MANAGEMENT
  // ==================
  Future<String?> getGoogleAccessToken() async {
    return _tokens['google_access_token'];
  }

  Future<String?> getFacebookAccessToken() async {
    return _tokens['facebook_access_token'];
  }

  Future<void> clearAllTokens() async {
    _tokens.clear();
  }

  // ==================
  // LAST LOGIN INFO
  // ==================
  Future<String?> getLastSocialProvider() async {
    if (await isSignedInGoogle()) {
      return 'google';
    } else if (await isSignedInFacebook()) {
      return 'facebook';
    }
    return null;
  }

  Future<void> saveLoginPreference(String provider) async {
    _preferences['last_login_provider'] = provider;
  }

  Future<String?> getLoginPreference() async {
    return _preferences['last_login_provider'];
  }

  // ==================
  // AUTO LOGIN
  // ==================
  Future<SocialUser?> tryAutoLogin() async {
    final provider = await getLoginPreference();

    if (provider == 'google' && await isSignedInGoogle()) {
      return SocialUser(
        id: _preferences['last_google_id'] ?? '',
        email: 'auto.google@gmail.com',
        displayName: 'Google User',
        photoUrl: 'https://via.placeholder.com/150',
        provider: 'google',
      );
    } else if (provider == 'facebook' && await isSignedInFacebook()) {
      return SocialUser(
        id: _preferences['last_facebook_user_id'] ?? '',
        email: 'auto.facebook@facebook.com',
        displayName: 'Facebook User',
        photoUrl: 'https://via.placeholder.com/150',
        provider: 'facebook',
      );
    }
    return null;
  }
}
