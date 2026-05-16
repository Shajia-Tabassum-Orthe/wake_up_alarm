import 'package:shared_preferences/shared_preferences.dart';
import 'package:alarm/alarm.dart';
import 'dart:convert';
import '../models/alarm_model.dart';

class AlarmService {
  static const String _alarmsKey = 'alarms';

  static Future<void> init() async {
    await Alarm.init();
  }

  static Future<List<AlarmModel>> getAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final String? alarmsJson = prefs.getString(_alarmsKey);
    if (alarmsJson == null) return [];
    final List<dynamic> alarmsList = json.decode(alarmsJson);
    return alarmsList.map((a) => AlarmModel.fromMap(a)).toList();
  }

  static Future<void> saveAlarm(AlarmModel alarm) async {
    final prefs = await SharedPreferences.getInstance();
    final alarms = await getAlarms();

    final alarmSettings = AlarmSettings(
      id: alarm.id,
      dateTime: alarm.time,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      fadeDuration: 3.0,
      notificationSettings: NotificationSettings(
        title: '🚨 Wake Up!',
        body: 'Alarm বন্ধ করতে Puzzle solve করো!',
        stopButton: 'Stop',
      ),
    );

    await Alarm.set(alarmSettings: alarmSettings);
    alarms.add(alarm);
    await prefs.setString(
        _alarmsKey, json.encode(alarms.map((a) => a.toMap()).toList()));
  }

  static Future<void> deleteAlarm(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final alarms = await getAlarms();
    await Alarm.stop(id);
    alarms.removeWhere((a) => a.id == id);
    await prefs.setString(
        _alarmsKey, json.encode(alarms.map((a) => a.toMap()).toList()));
  }

  static Future<void> toggleAlarm(int id, bool isActive) async {
    final prefs = await SharedPreferences.getInstance();
    final alarms = await getAlarms();
    final index = alarms.indexWhere((a) => a.id == id);
    if (index != -1) {
      alarms[index].isActive = isActive;
      if (!isActive) await Alarm.stop(id);
      await prefs.setString(
          _alarmsKey, json.encode(alarms.map((a) => a.toMap()).toList()));
    }
  }
}