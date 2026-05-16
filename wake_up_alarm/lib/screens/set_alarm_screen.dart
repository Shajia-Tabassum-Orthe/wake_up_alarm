import 'package:flutter/material.dart';
import '../models/alarm_model.dart';
import '../services/alarm_service.dart';

class SetAlarmScreen extends StatefulWidget {
  @override
  _SetAlarmScreenState createState() => _SetAlarmScreenState();
}

class _SetAlarmScreenState extends State<SetAlarmScreen> {
  TimeOfDay _selectedTime = TimeOfDay.now();
  List<bool> _days = List.filled(7, false);
  String _taskType = 'shake';
  String _puzzleType = 'math';
  String _difficulty = 'medium';
  final TextEditingController _nameController =
      TextEditingController(text: 'My Alarm');
  final List<String> _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _saveAlarm() async {
    final now = DateTime.now();
    final alarmTime = DateTime(
      now.year, now.month, now.day,
      _selectedTime.hour, _selectedTime.minute,
    );

    final alarm = AlarmModel(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      time: alarmTime,
      days: _days,
      taskType: _taskType,
      puzzleType: _puzzleType,
      difficulty: _difficulty,
      name: _nameController.text.trim().isEmpty
          ? 'My Alarm'
          : _nameController.text.trim(),
    );

    await AlarmService.saveAlarm(alarm);
    Navigator.pop(context, true);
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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text('Set Alarm',
                      style: TextStyle(
                        color: Colors.white,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Time Picker
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.deepPurple, Colors.purple.shade900],
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _selectedTime.format(context),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('Tap to change time',
                                style: TextStyle(color: Colors.white70, fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 25),

                      // Alarm Name
                      Text('Alarm Name',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      TextField(
                        controller: _nameController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'e.g. Morning Workout',
                          hintStyle: TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.label_outline, color: Colors.deepPurple),
                        ),
                      ),
                      SizedBox(height: 25),

                      // Days
                      Text('Repeat Days',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (i) {
                          return GestureDetector(
                            onTap: () => setState(() => _days[i] = !_days[i]),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _days[i] ? Colors.deepPurple : Colors.grey.shade800,
                                borderRadius: BorderRadius.circular(21),
                                border: Border.all(
                                  color: _days[i] ? Colors.purple.shade300 : Colors.transparent,
                                ),
                              ),
                              child: Center(
                                child: Text(_dayNames[i],
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  )),
                              ),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 25),

                      // Task Type
                      Text('Wake-up Task',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      _buildOption('taskType', 'shake', '📳 Phone Shake', 'Shake your phone to wake up'),
                      _buildOption('taskType', 'type', '⌨️ Text Typing', 'Type a phrase to wake up'),
                      _buildOption('taskType', 'qr', '📷 QR Code Scan', 'Scan a QR code to wake up'),
                      SizedBox(height: 25),

                      // Puzzle Type
                      Text('Puzzle Type',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      _buildOption('puzzleType', 'math', '🔢 Math Puzzle', 'Solve a math problem'),
                      _buildOption('puzzleType', 'memory', '🧠 Memory Puzzle', 'Test your memory'),
                      SizedBox(height: 25),

                      // Difficulty
                      Text('Puzzle Difficulty',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          _buildDifficulty('easy', '😊 Easy', Colors.green),
                          SizedBox(width: 10),
                          _buildDifficulty('medium', '😐 Medium', Colors.orange),
                          SizedBox(width: 10),
                          _buildDifficulty('hard', '😈 Hard', Colors.red),
                        ],
                      ),
                      SizedBox(height: 35),

                      // Save Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          minimumSize: Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: _saveAlarm,
                        child: Text('Save Alarm ✅',
                          style: TextStyle(fontSize: 18, color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(String type, String value, String label, String subtitle) {
    bool selected = type == 'taskType' ? _taskType == value : _puzzleType == value;
    return GestureDetector(
      onTap: () => setState(() {
        if (type == 'taskType') _taskType = value;
        else _puzzleType = value;
      }),
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? Colors.deepPurple.withOpacity(0.3) : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.deepPurple : Colors.grey.shade800,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? Colors.deepPurple.shade300 : Colors.grey,
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                Text(subtitle,
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficulty(String value, String label, Color color) {
    bool selected = _difficulty == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _difficulty = value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.3) : Colors.grey.shade900,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : Colors.grey.shade800,
            ),
          ),
          child: Center(
            child: Text(label,
              style: TextStyle(
                color: selected ? color : Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              )),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}