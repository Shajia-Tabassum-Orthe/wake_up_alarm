import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'dart:math';
import '../services/streak_service.dart';

class PuzzleScreen extends StatefulWidget {
  final int alarmId;
  final String difficulty;
  PuzzleScreen({required this.alarmId, this.difficulty = 'medium'});

  @override
  _PuzzleScreenState createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  int _num1 = 0, _num2 = 0;
  String _operator = '+';
  int _correctAnswer = 0;
  List<int> _options = [];
  String _message = '';
  int _totalAttempts = 0;
  bool _solved = false;
  double _volume = 0.5;

  final List<String> _motivationalMessages = [
    "💪 You can do this! Stay strong!",
    "🔥 Champions wake up early!",
    "⚡ Rise and shine! The world is waiting!",
    "🏆 Every morning is a new opportunity!",
    "🌟 Success belongs to those who wake up!",
    "🎯 Focus! Solve it and start your day!",
    "🚀 Your future self will thank you!",
    "😤 No excuses! Solve the puzzle!",
    "🌅 Great things happen to those who wake up!",
    "💡 A sharp mind starts with waking up on time!",
  ];

  String get _randomMotivation {
    final rand = Random();
    return _motivationalMessages[rand.nextInt(_motivationalMessages.length)];
  }

  late String _currentMotivation;

  @override
  void initState() {
    super.initState();
    _currentMotivation = _randomMotivation;
    _generatePuzzle();
  }

  void _generatePuzzle() {
    final rand = Random();
    int maxNum;
    List<String> ops;

    switch (widget.difficulty) {
      case 'easy':
        maxNum = 10;
        ops = ['+', '-'];
        break;
      case 'hard':
        maxNum = 50;
        ops = ['+', '-', '*'];
        break;
      default:
        maxNum = 20;
        ops = ['+', '-', '*'];
    }

    _num1 = rand.nextInt(maxNum) + 1;
    _num2 = rand.nextInt(maxNum) + 1;
    _operator = ops[rand.nextInt(ops.length)];

    switch (_operator) {
      case '+': _correctAnswer = _num1 + _num2; break;
      case '-': _correctAnswer = _num1 - _num2; break;
      case '*': _correctAnswer = _num1 * _num2; break;
    }

    _options = [_correctAnswer];
    while (_options.length < 4) {
      int fake = _correctAnswer + rand.nextInt(10) - 5;
      if (!_options.contains(fake)) _options.add(fake);
    }
    _options.shuffle();

    setState(() => _message = '');
  }

  Future<void> _increaseVolume() async {
    if (widget.alarmId == 0) return;
    _volume = (_volume + 0.15).clamp(0.0, 1.0);

    // Alarm restart with higher volume
    final alarmSettings = AlarmSettings(
      id: widget.alarmId,
      dateTime: DateTime.now().add(Duration(seconds: 1)),
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      volume: _volume,
      fadeDuration: 0,
      notificationSettings: NotificationSettings(
        title: '🚨 Wake Up!',
        body: 'Wrong answer! Volume increased!',
        stopButton: 'Stop',
      ),
    );
    await Alarm.set(alarmSettings: alarmSettings);
  }

  void _checkAnswer(int answer) async {
    if (answer == _correctAnswer) {
      if (widget.alarmId != 0) {
        await Alarm.stop(widget.alarmId);
      }
      await StreakService.recordWakeUp();
      setState(() {
        _solved = true;
        _message = '✅ Correct! Well done!';
      });
      await Future.delayed(Duration(seconds: 1));
      Navigator.pop(context, true);
    } else {
      _totalAttempts++;
      await _increaseVolume();
      setState(() {
        _currentMotivation = _randomMotivation;
        _message = '❌ Wrong! New puzzle! (Attempt $_totalAttempts)';
      });
      await Future.delayed(Duration(milliseconds: 300));
      _generatePuzzle();
    }
  }

  Color get _difficultyColor {
    switch (widget.difficulty) {
      case 'easy': return Colors.green;
      case 'hard': return Colors.red;
      default: return Colors.orange;
    }
  }

  String get _difficultyLabel {
    switch (widget.difficulty) {
      case 'easy': return '😊 Easy';
      case 'hard': return '😈 Hard';
      default: return '😐 Medium';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => widget.alarmId == 0,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 20),

                Text(
                  '🧠 Solve the Puzzle!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),

                // Difficulty Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: _difficultyColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _difficultyColor),
                  ),
                  child: Text(
                    _difficultyLabel,
                    style: TextStyle(
                      color: _difficultyColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10),

                // Warning
                Text(
                  widget.alarmId != 0
                      ? '⚠️ Solve to turn off the alarm!'
                      : 'Test your puzzle skills',
                  style: TextStyle(color: Colors.red, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),

                // Motivational Message
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade900.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.deepPurple.shade700),
                  ),
                  child: Text(
                    _currentMotivation,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Volume Warning
                if (_totalAttempts > 0)
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade900.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade700),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.volume_up, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Volume increased! Attempts: $_totalAttempts',
                          style: TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: 20),

                // Puzzle Card
                Container(
                  padding: EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$_num1 $_operator $_num2 = ?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // Options
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 2.5,
                  children: _options.map((opt) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade800,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: _solved ? null : () => _checkAnswer(opt),
                      child: Text(
                        '$opt',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20),

                // Message
                if (_message.isNotEmpty)
                  Text(
                    _message,
                    style: TextStyle(
                      color: _message.contains('✅') ? Colors.green : Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}