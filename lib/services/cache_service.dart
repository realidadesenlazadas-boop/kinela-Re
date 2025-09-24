import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const _ns = 'kinela_cache_v1:';

  static Future<void> saveJson(String key, Object? jsonObj) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = json.encode({
      'savedAt': DateTime.now().toIso8601String(),
      'data': jsonObj,
    });
    await prefs.setString('$_ns$key', payload);
  }

  static Future<Map<String, dynamic>?> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_ns$key');
    if (raw == null) return null;
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_ns$key');
  }
}
