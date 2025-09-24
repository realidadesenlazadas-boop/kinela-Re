import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cache_service.dart';

class SyncResult<T> {
  final T data;
  final bool fromCache;
  final DateTime? cachedAt;
  SyncResult({required this.data, required this.fromCache, this.cachedAt});
}

class SyncManager {
  static const scheduleKey = 'week_schedule';

  static Future<SyncResult<List<Map<String, dynamic>>>> loadWeekSchedule({
    required int season,
    required int week,
    required Uri endpoint,
  }) async {
    try {
      final res = await http.get(endpoint).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final list = (json.decode(res.body) as List).cast<Map<String, dynamic>>();
        await CacheService.saveJson('$scheduleKey:$season:$week', list);
        return SyncResult(data: list, fromCache: false);
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (_) {
      final cached = await CacheService.readJson('$scheduleKey:$season:$week');
      if (cached != null) {
        final savedAt = DateTime.tryParse((cached['savedAt'] ?? '') as String);
        final data = (cached['data'] as List).cast<Map<String, dynamic>>();
        return SyncResult(data: data, fromCache: true, cachedAt: savedAt);
      }
      rethrow;
    }
  }
}
