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
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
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
            difficulty: alarm.difficulty,
          ),
        ),
      );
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

  String _getAmPm(DateTime time) => time.hour < 12 ? 'AM' : 'PM';

  String _getNextAlarmText(DateTime alarmTime) {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, alarmTime.hour, alarmTime.minute);
    if (next.isBefore(now)) next = next.add(Duration(days: 1));
    final diff = next.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) return 'in ${hours}h ${minutes}m';
    return 'in ${minutes}m';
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

  Color _getAlarmColor(int index) {
    final colors = [
      Color(0xFF6C63FF),
      Color(0xFF00BFA5),
      Color(0xFFFF6B6B),
      Color(0xFFFFB347),
      Color(0xFF4FC3F7),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Good Morning! ☀️',
                          style: TextStyle(
                            color: Color(0xFF1A1A2E),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          )),
                      Text('No Snooze. No Excuse.',
                          style: TextStyle(
                            color: Color(0xFF6C63FF),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          )),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => StreakScreen()))
                        .then((_) => _loadData()),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF6B6B), Color(0xFFFFB347)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFFF6B6B).withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text('🔥', style: TextStyle(fontSize: 16)),
                          SizedBox(width: 6),
                          Text('$_streak day${_streak == 1 ? '' : 's'}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Quote Card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF6C63FF).withOpacity(0.3),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Text('💬', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dailyQuote,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Alarm List Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Alarms',
                      style: TextStyle(
                        color: Color(0xFF1A1A2E),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      )),
                  Text('${_alarms.length} set',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),

            SizedBox(height: 12),

            // Alarm List
            Expanded(
              child: _alarms.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Color(0xFF6C63FF).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.alarm_off,
                                size: 64, color: Color(0xFF6C63FF)),
                          ),
                          SizedBox(height: 16),
                          Text('No alarms yet',
                              style: TextStyle(
                                color: Color(0xFF1A1A2E),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              )),
                          SizedBox(height: 8),
                          Text('Tap + to add your first alarm',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 14)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _alarms.length,
                      itemBuilder: (context, index) {
                        final alarm = _alarms[index];
                        final color = _getAlarmColor(index);
                        return GestureDetector(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SetAlarmScreen(alarm: alarm),
                              ),
                            );
                            if (result == true) _loadData();
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(      // ✅ FIX: decoration এখন Container এর ভেতরে
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(0.15),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                              border: Border(
                                left: BorderSide(
                                  color: alarm.isActive
                                      ? color
                                      : Colors.grey.shade300,
                                  width: 4,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(_formatTime(alarm.time),
                                              style: TextStyle(
                                                color: alarm.isActive
                                                    ? Color(0xFF1A1A2E)
                                                    : Colors.grey,
                                                fontSize: 38,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -1,
                                              )),
                                          SizedBox(width: 6),
                                          Padding(
                                            padding:
                                                EdgeInsets.only(bottom: 6),
                                            child: Text(_getAmPm(alarm.time),
                                                style: TextStyle(
                                                  color: alarm.isActive
                                                      ? color
                                                      : Colors.grey,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                )),
                                          ),
                                        ],
                                      ),
                                      Text(alarm.name,
                                          style: TextStyle(
                                            color: Color(0xFF1A1A2E),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          )),
                                      SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.repeat,
                                              size: 12, color: Colors.grey),
                                          SizedBox(width: 4),
                                          Text(_getDayLabel(alarm.days),
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              )),
                                        ],
                                      ),
                                      if (alarm.isActive) ...[
                                        SizedBox(height: 4),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: color.withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                              '⏰ ${_getNextAlarmText(alarm.time)}',
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              )),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      Switch(
                                        value: alarm.isActive,
                                        activeColor: color,
                                        onChanged: (val) async {
                                          await AlarmService.toggleAlarm(
                                              alarm.id, val);
                                          _loadData();
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete_outline,
                                            color: Colors.red.shade300),
                                        onPressed: () async {
                                          await AlarmService.deleteAlarm(
                                              alarm.id);
                                          _loadData();
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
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
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.extension_outlined,
                          color: Color(0xFFFF6B6B)),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PuzzleScreen(alarmId: 0))),
                      tooltip: 'Test Puzzle',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF6C63FF).withOpacity(0.4),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          minimumSize: Size(0, 52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => SetAlarmScreen()));
                          if (result == true) _loadData();
                        },
                        icon: Icon(Icons.add, color: Colors.white),
                        label: Text('Set Alarm',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}