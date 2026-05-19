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
    if (_streak == 0) return 'Start today! 💪';
    if (_streak < 3) return 'Great start! Keep going! 🔥';
    if (_streak < 7) return 'Amazing! You are on a roll! ⚡';
    if (_streak < 14) return 'Over a week! Incredible! 🏆';
    if (_streak < 30) return 'You are a Champion! 👑';
    return 'LEGEND! Unbelievable! 🌟';
  }

  String _getBadge() {
    if (_streak >= 30) return '🌟';
    if (_streak >= 14) return '👑';
    if (_streak >= 7) return '🏆';
    if (_streak >= 3) return '⚡';
    if (_streak >= 1) return '🔥';
    return '😴';
  }

  Color _getStreakColor() {
    if (_streak >= 30) return Color(0xFFFFD700);
    if (_streak >= 14) return Color(0xFFE040FB);
    if (_streak >= 7) return Color(0xFFFF6B6B);
    if (_streak >= 3) return Color(0xFFFFB347);
    if (_streak >= 1) return Color(0xFF6C63FF);
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final streakColor = _getStreakColor();

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new,
                      color: Color(0xFF1A1A2E)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text('Progress & Streak',
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    )),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Main Streak Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [streakColor, streakColor.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: streakColor.withOpacity(0.4),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(_getBadge(),
                            style: TextStyle(fontSize: 60)),
                          SizedBox(height: 8),
                          Text('$_streak',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 80,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            )),
                          Text('Day Streak',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            )),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF6C63FF).withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.alarm_on,
                                  color: Color(0xFF6C63FF), size: 32),
                                SizedBox(height: 8),
                                Text('$_total',
                                  style: TextStyle(
                                    color: Color(0xFF1A1A2E),
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  )),
                                Text('Total Wake-ups',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  )),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFFFB347).withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.emoji_events,
                                  color: Color(0xFFFFB347), size: 32),
                                SizedBox(height: 8),
                                Text(_streak >= 30
                                  ? '🌟'
                                  : _streak >= 14
                                    ? '👑'
                                    : _streak >= 7
                                      ? '🏆'
                                      : '🎯',
                                  style: TextStyle(fontSize: 32)),
                                Text('Current Badge',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Motivational Message
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: streakColor.withOpacity(0.3), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: streakColor.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        _getMotivationalMessage(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF1A1A2E),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Milestone Badges
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Milestone Badges',
                            style: TextStyle(
                              color: Color(0xFF1A1A2E),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            )),
                          SizedBox(height: 16),
                          _buildMilestone('🔥', '1 Day', 1),
                          _buildMilestone('⚡', '3 Days', 3),
                          _buildMilestone('🏆', '7 Days', 7),
                          _buildMilestone('👑', '14 Days', 14),
                          _buildMilestone('🌟', '30 Days', 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestone(String emoji, String label, int required) {
    final achieved = _streak >= required;
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: achieved
                ? Color(0xFF6C63FF).withOpacity(0.1)
                : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji,
                style: TextStyle(
                  fontSize: 22,
                  color: achieved ? null : null,
                )),
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                  style: TextStyle(
                    color: achieved
                      ? Color(0xFF1A1A2E)
                      : Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  )),
                Text('$required day streak',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  )),
              ],
            ),
          ),
          if (achieved)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFF69F0AE).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Achieved!',
                style: TextStyle(
                  color: Color(0xFF00BFA5),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                )),
            )
          else
            Text('$required days needed',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              )),
        ],
      ),
    );
  }
}