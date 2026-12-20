import 'package:shared_preferences/shared_preferences.dart';

/// 会话持久化：只保存 token 与服务器地址，不缓存敏感信息。
class SessionStorage {
  static const _keyToken = 'farm_auth_token';
  static const _keyBaseUrl = 'farm_base_url';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> loadToken() async {
    final prefs = await _prefs;
    return prefs.getString(_keyToken);
  }

  Future<void> saveToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_keyToken, token);
  }

  Future<void> clearToken() async {
    final prefs = await _prefs;
    await prefs.remove(_keyToken);
  }

  Future<String?> loadBaseUrl() async {
    final prefs = await _prefs;
    return prefs.getString(_keyBaseUrl);
  }

  Future<void> saveBaseUrl(String baseUrl) async {
    final prefs = await _prefs;
    await prefs.setString(_keyBaseUrl, baseUrl);
  }
}
