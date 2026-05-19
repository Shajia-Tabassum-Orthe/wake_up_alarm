import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  static const String _streakKey = 'streak';
  static const String _lastWakeKey = 'lastWake';
  static const String _totalKey = 'totalWakeUps';
  static const String _historyKey = 'wakeHistory';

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

    // Save wake history
    List<String> history =
        prefs.getStringList(_historyKey) ?? [];

    String todayString =
        today.toIso8601String().split('T')[0];

    if (!history.contains(todayString)) {
      history.add(todayString);
    }

    await prefs.setStringList(_historyKey, history);
  }

  // Weekly chart data
  static Future<List<bool>> getWeeklyData() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history =
        prefs.getStringList(_historyKey) ?? [];

    List<bool> weeklyData = [];

    for (int i = 6; i >= 0; i--) {
      DateTime day =
          DateTime.now().subtract(Duration(days: i));

      String formattedDay =
          day.toIso8601String().split('T')[0];

      weeklyData.add(history.contains(formattedDay));
    }

    return weeklyData;
  }
}