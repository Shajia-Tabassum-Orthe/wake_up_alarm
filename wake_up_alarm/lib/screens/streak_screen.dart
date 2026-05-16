import 'package:flutter/material.dart';
import '../services/streak_service.dart';

class StreakScreen extends StatefulWidget {
  @override
  _StreakScreenState createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  int _streak = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final streak = await StreakService.getStreak();
    final total = await StreakService.getTotalWakeUps();
    setState(() {
      _streak = streak;
      _total = total;
    });
  }

  String _getMotivationalMessage() {
    if (_streak == 0) return 'আজই শুরু করো! 💪';
    if (_streak < 3) return 'ভালো শুরু! চালিয়ে যাও! 🔥';
    if (_streak < 7) return 'দারুণ! তুমি পারছো! ⚡';
    if (_streak < 14) return 'অসাধারণ! এক সপ্তাহেরও বেশি! 🏆';
    if (_streak < 30) return 'তুমি একজন Champion! 👑';
    return 'Legend! অবিশ্বাস্য! 🌟';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Progress & Streak', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Streak Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purple.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  Text('🔥', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 10),
                  Text('$_streak', style: TextStyle(
                    color: Colors.white,
                    fontSize: 80,
                    fontWeight: FontWeight.bold,
                  )),
                  Text('দিনের Streak', style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  )),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Total Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.alarm_on, color: Colors.deepPurple, size: 40),
                  SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$_total বার', style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      )),
                      Text('মোট Wake-up', style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      )),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Motivational Message
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade900,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                _getMotivationalMessage(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}