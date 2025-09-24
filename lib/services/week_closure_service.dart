import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Administra el "cierre de semana": se ejecuta una sola vez
/// cuando la fecha/hora actual >= (lastGameEnd + 1 día).
class WeekClosureService {
  static const _ns = 'kinela_week_closure_v1:'; // keys: season:week -> {...}

  /// Guarda la hora fin del último juego de la semana (UTC o local, pero sé consistente).
  static Future<void> saveLastGameEnd({
    required int season,
    required int week,
    required DateTime lastGameEnd,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_ns$season:$week';
    final raw = prefs.getString(key);
    final map = raw == null ? <String, dynamic>{} : json.decode(raw) as Map<String, dynamic>;
    map['lastGameEnd'] = lastGameEnd.toIso8601String();
    await prefs.setString(key, json.encode(map));
  }

  /// Marca si ya cerraste la semana (para no duplicar premios).
  static Future<void> markClosed({
    required int season,
    required int week,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_ns$season:$week';
    final raw = prefs.getString(key);
    final map = raw == null ? <String, dynamic>{} : json.decode(raw) as Map<String, dynamic>;
    map['closedAt'] = DateTime.now().toIso8601String();
    await prefs.setString(key, json.encode(map));
  }

  static Future<bool> isClosed({
    required int season,
    required int week,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_ns$season:$week';
    final raw = prefs.getString(key);
    if (raw == null) return false;
    final map = json.decode(raw) as Map<String, dynamic>;
    return map['closedAt'] != null;
  }

  /// Devuelve true si ya toca cerrar (now >= lastGameEnd + 1 day) y aún no está cerrada.
  static Future<bool> shouldCloseNow({
    required int season,
    required int week,
    required DateTime now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_ns$season:$week';
    final raw = prefs.getString(key);
    if (raw == null) return false;
    final map = json.decode(raw) as Map<String, dynamic>;
    if (map['closedAt'] != null) return false;
    final lastStr = map['lastGameEnd'] as String?;
    if (lastStr == null) return false;
    final last = DateTime.tryParse(lastStr);
    if (last == null) return false;
    final closeMoment = last.add(const Duration(days: 1));
    return !now.isBefore(closeMoment); // now >= closeMoment
  }
}
