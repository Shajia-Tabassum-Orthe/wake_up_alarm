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
  ];

  late String _currentMotivation;

  @override
  void initState() {
    super.initState();
    _currentMotivation =
      _motivationalMessages[Random().nextInt(_motivationalMessages.length)];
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
      if (widget.alarmId != 0) await Alarm.stop(widget.alarmId);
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
        _currentMotivation = _motivationalMessages[
          Random().nextInt(_motivationalMessages.length)];
        _message = '❌ Wrong! New puzzle! (Attempt $_totalAttempts)';
      });
      await Future.delayed(Duration(milliseconds: 300));
      _generatePuzzle();
    }
  }

  Color get _difficultyColor {
    switch (widget.difficulty) {
      case 'easy': return Color(0xFF69F0AE);
      case 'hard': return Color(0xFFFF6B6B);
      default: return Color(0xFFFFB347);
    }
  }

  String get _difficultyLabel {
    switch (widget.difficulty) {
      case 'easy': return '😊 Easy';
      case 'hard': return '😈 Hard';
      default: return '😐 Medium';
    }
  }

  final List<Color> _optionColors = [
    Color(0xFF6C63FF),
    Color(0xFF00BFA5),
    Color(0xFFFF6B6B),
    Color(0xFFFFB347),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => widget.alarmId == 0,
      child: Scaffold(
        backgroundColor: Color(0xFFF8F9FF),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(height: 10),

                // Title
                Text('🧠 Solve the Puzzle!',
                  style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  )),
                SizedBox(height: 12),

                // Difficulty + Warning row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _difficultyColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _difficultyColor.withOpacity(0.5)),
                      ),
                      child: Text(_difficultyLabel,
                        style: TextStyle(
                          color: _difficultyColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        )),
                    ),
                    if (widget.alarmId != 0) ...[
                      SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFFFF6B6B).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Color(0xFFFF6B6B).withOpacity(0.4)),
                        ),
                        child: Text('⚠️ Solve to stop!',
                          style: TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          )),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 16),

                // Motivational Message
                Container(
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
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    _currentMotivation,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Volume warning
                if (_totalAttempts > 0)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFFFF6B6B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color(0xFFFF6B6B).withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.volume_up,
                          color: Color(0xFFFF6B6B), size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Volume increased! Attempts: $_totalAttempts',
                          style: TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          )),
                      ],
                    ),
                  ),
                SizedBox(height: 16),

                // Puzzle Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text('$_num1 $_operator $_num2 = ?',
                        style: TextStyle(
                          color: Color(0xFF1A1A2E),
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        )),
                      Text('Choose the correct answer',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        )),
                    ],
                  ),
                ),
                SizedBox(height: 20),

                // Options Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: List.generate(_options.length, (index) {
                    final color = _optionColors[index];
                    return GestureDetector(
                      onTap: _solved
                        ? null
                        : () => _checkAnswer(_options[index]),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: color.withOpacity(0.4), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.15),
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text('${_options[index]}',
                            style: TextStyle(
                              color: color,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            )),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 20),

                // Message
                if (_message.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _message.contains('✅')
                        ? Color(0xFF69F0AE).withOpacity(0.15)
                        : Color(0xFFFF6B6B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _message,
                      style: TextStyle(
                        color: _message.contains('✅')
                          ? Color(0xFF00BFA5)
                          : Color(0xFFFF6B6B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      )),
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