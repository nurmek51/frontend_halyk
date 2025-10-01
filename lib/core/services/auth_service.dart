import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/domain/entities/auth_entities.dart';

class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _accountIdKey = 'account_id';
  static const String _phoneNumberKey = 'phone_number';
  static const String _expiresAtKey = 'expires_at';

  final SharedPreferences _prefs;

  AuthService(this._prefs);

  Future<void> saveAuthContext(AuthContext context, {int? expiresIn}) async {
    await _prefs.setString(_accessTokenKey, context.tokens.accessToken);
    await _prefs.setString(_refreshTokenKey, context.tokens.refreshToken);
    await _prefs.setString(_accountIdKey, context.accountId);
    await _prefs.setString(_phoneNumberKey, context.phoneNumber);

    // Calculate expiry based on provided expiresIn or default to 1 hour
    final now = DateTime.now().millisecondsSinceEpoch;
    final expiryTime = now + ((expiresIn ?? 3600) * 1000);
    await _prefs.setInt(_expiresAtKey, expiryTime);
  }

  Future<AuthContext?> getAuthContext() async {
    final accessToken = _prefs.getString(_accessTokenKey);
    final refreshToken = _prefs.getString(_refreshTokenKey);
    final accountId = _prefs.getString(_accountIdKey);
    final phoneNumber = _prefs.getString(_phoneNumberKey);

    if (accessToken != null &&
        refreshToken != null &&
        accountId != null &&
        phoneNumber != null) {
      return AuthContext(
        accountId: accountId,
        phoneNumber: phoneNumber,
        tokens: AuthTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        ),
      );
    }
    return null;
  }

  Future<String?> getAccessToken() async {
    return _prefs.getString(_accessTokenKey);
  }

  Future<void> clearAuth() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
    await _prefs.remove(_accountIdKey);
    await _prefs.remove(_phoneNumberKey);
    await _prefs.remove(_expiresAtKey);
  }

  Future<String?> getRefreshToken() async {
    return _prefs.getString(_refreshTokenKey);
  }

  Future<void> updateTokens(AuthTokens tokens, {int? expiresIn}) async {
    await _prefs.setString(_accessTokenKey, tokens.accessToken);
    await _prefs.setString(_refreshTokenKey, tokens.refreshToken);

    // Update expiry time based on provided expiresIn or default to 1 hour
    final now = DateTime.now().millisecondsSinceEpoch;
    final expiryTime = now + ((expiresIn ?? 3600) * 1000);
    await _prefs.setInt(_expiresAtKey, expiryTime);
  }

  Future<bool> isTokenExpired() async {
    final expiresAt = _prefs.getInt(_expiresAtKey);
    if (expiresAt == null) return true;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    return now >= expiresAt;
  }

  Future<bool> isTokenExpiringSoon({int bufferMinutes = 5}) async {
    final expiresAt = _prefs.getInt(_expiresAtKey);
    if (expiresAt == null) return true;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    final bufferTime = bufferMinutes * 60 * 1000; // Convert to milliseconds
    return now >= (expiresAt - bufferTime);
  }
}
