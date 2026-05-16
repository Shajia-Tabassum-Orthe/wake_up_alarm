import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  static const String _streakKey = 'streak';
  static const String _lastWakeKey = 'lastWake';
  static const String _totalKey = 'totalWakeUps';

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<int> getTotalWakeUps() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalKey) ?? 0;
  }

  static Future<void> recordWakeUp() async {
    final prefs = await SharedPreferences.getInstance();
    final lastWake = prefs.getString(_lastWakeKey);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int streak = prefs.getInt(_streakKey) ?? 0;
    int total = prefs.getInt(_totalKey) ?? 0;

    if (lastWake != null) {
      final last = DateTime.parse(lastWake);
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = today.difference(lastDay).inDays;

      if (diff == 1) {
        streak++;
      } else if (diff > 1) {
        streak = 1;
      }
    } else {
      streak = 1;
    }

    total++;
    await prefs.setInt(_streakKey, streak);
    await prefs.setInt(_totalKey, total);
    await prefs.setString(_lastWakeKey, now.toIso8601String());
  }
}