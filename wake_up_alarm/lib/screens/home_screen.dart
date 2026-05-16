import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import '../models/alarm_model.dart';
import '../services/alarm_service.dart';
import '../services/streak_service.dart';
import 'set_alarm_screen.dart';
import 'puzzle_screen.dart';
import 'streak_screen.dart';
import 'task_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AlarmModel> _alarms = [];
  int _streak = 0;
  final List<String> _quotes = [
    "Wake up with determination. Go to bed with satisfaction.",
    "Every morning is a chance to be better.",
    "Success starts with waking up on time.",
    "Don't snooze your dreams.",
    "Rise up, start fresh, be thankful.",
    "Your future is created by what you do today.",
    "Hard work beats talent when talent doesn't wake up.",
  ];

  String get _dailyQuote {
    final index = DateTime.now().day % _quotes.length;
    return _quotes[index];
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _listenToAlarm();
  }

  void _listenToAlarm() {
    Alarm.ringStream.stream.listen((alarmSettings) async {
      if (mounted) {
        final alarms = await AlarmService.getAlarms();
        final alarm = alarms.firstWhere(
          (a) => a.id == alarmSettings.id,
          orElse: () => AlarmModel(
            id: alarmSettings.id,
            time: DateTime.now(),
            days: List.filled(7, false),
            taskType: 'shake',
            puzzleType: 'math',
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaskScreen(
              alarmId: alarmSettings.id,
              taskType: alarm.taskType,
            ),
          ),
        );
      }
    });
  }

  Future<void> _loadData() async {
    final alarms = await AlarmService.getAlarms();
    final streak = await StreakService.getStreak();
    setState(() {
      _alarms = alarms;
      _streak = streak;
    });
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getAmPm(DateTime time) {
    return time.hour < 12 ? 'AM' : 'PM';
  }

  String _getNextAlarmText(DateTime alarmTime) {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, alarmTime.hour, alarmTime.minute);
    if (next.isBefore(now)) next = next.add(Duration(days: 1));
    final diff = next.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) return 'in $hours hr ${minutes} min';
    return 'in $minutes min';
  }

  String _getDayLabel(List<bool> days) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selected = <String>[];
    for (int i = 0; i < days.length; i++) {
      if (days[i]) selected.add(dayNames[i]);
    }
    if (selected.isEmpty) return 'One time';
    if (selected.length == 7) return 'Every day';
    return selected.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0A0A), Color(0xFF1A0A2E), Color(0xFF0A0A0A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Wake Up Alarm 🚨',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          )),
                        Text('No Snooze. No Excuse.',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => StreakScreen())),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade900,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text('🔥', style: TextStyle(fontSize: 18)),
                            SizedBox(width: 6),
                            Text('$_streak day streak',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Quote Card
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade900.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.deepPurple.shade700, width: 1),
                  ),
                  child: Row(
                    children: [
                      Text('💬', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _dailyQuote,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Alarm List
              Expanded(
                child: _alarms.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.alarm_off, size: 80, color: Colors.grey.shade700),
                          SizedBox(height: 20),
                          Text('No alarms set',
                            style: TextStyle(color: Colors.grey, fontSize: 18)),
                          SizedBox(height: 8),
                          Text('Tap + to add an alarm',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _alarms.length,
                      itemBuilder: (context, index) {
                        final alarm = _alarms[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 15),
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: alarm.isActive
                              ? Colors.deepPurple.shade900.withOpacity(0.6)
                              : Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: alarm.isActive
                                ? Colors.deepPurple.shade600
                                : Colors.grey.shade800,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(_formatTime(alarm.time),
                                        style: TextStyle(
                                          color: alarm.isActive ? Colors.white : Colors.grey,
                                          fontSize: 42,
                                          fontWeight: FontWeight.bold,
                                        )),
                                      SizedBox(width: 8),
                                      Padding(
                                        padding: EdgeInsets.only(bottom: 6),
                                        child: Text(_getAmPm(alarm.time),
                                          style: TextStyle(
                                            color: Colors.deepPurple.shade300,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          )),
                                      ),
                                    ],
                                  ),
                                  Text(_getDayLabel(alarm.days),
                                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                                  SizedBox(height: 4),
                                  if (alarm.isActive)
                                    Text(_getNextAlarmText(alarm.time),
                                      style: TextStyle(
                                        color: Colors.deepPurple.shade300,
                                        fontSize: 12,
                                      )),
                                  SizedBox(height: 4),
                                  Text(alarm.name,
  style: TextStyle(
    color: Colors.white70,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  )),
SizedBox(height: 2),
Text('Task: ${alarm.taskType} | Puzzle: ${alarm.puzzleType}',
  style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                                ],
                              ),
                              Column(
                                children: [
                                  Switch(
                                    value: alarm.isActive,
                                    activeColor: Colors.deepPurple,
                                    onChanged: (val) async {
                                      await AlarmService.toggleAlarm(alarm.id, val);
                                      _loadData();
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                                    onPressed: () async {
                                      await AlarmService.deleteAlarm(alarm.id);
                                      _loadData();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              ),

              // Bottom Buttons
              Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade900,
                          minimumSize: Size(0, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => PuzzleScreen(alarmId: 0))),
                        child: Text('🧩 Test Puzzle',
                          style: TextStyle(color: Colors.white, fontSize: 15)),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          minimumSize: Size(0, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => SetAlarmScreen()));
                          if (result == true) _loadData();
                        },
                        child: Text('+ Set Alarm',
                          style: TextStyle(color: Colors.white, fontSize: 16,
                            fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}