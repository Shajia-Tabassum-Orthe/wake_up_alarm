import 'package:flutter/material.dart';
import '../models/alarm_model.dart';
import '../services/alarm_service.dart';

class SetAlarmScreen extends StatefulWidget {
  final AlarmModel? alarm;

  const SetAlarmScreen({Key? key, this.alarm}) : super(key: key);

  @override
  _SetAlarmScreenState createState() => _SetAlarmScreenState();
}

class _SetAlarmScreenState extends State<SetAlarmScreen> {
  late TimeOfDay _selectedTime;
  late List<bool> _days;
  late String _taskType;
  late String _puzzleType;
  late String _difficulty;
  late TextEditingController _nameController;

  final List<String> _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.alarm != null) {
      final a = widget.alarm!;
      _selectedTime = TimeOfDay.fromDateTime(a.time);
      _days = List.from(a.days);
      _taskType = a.taskType;
      _puzzleType = a.puzzleType;
      _difficulty = a.difficulty;
      _nameController = TextEditingController(text: a.name);
    } else {
      _selectedTime = TimeOfDay.now();
      _days = List.filled(7, false);
      _taskType = 'shake';
      _puzzleType = 'math';
      _difficulty = 'medium';
      _nameController = TextEditingController(text: 'My Alarm');
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF6C63FF),
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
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
      id: widget.alarm?.id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      time: alarmTime,
      days: _days,
      taskType: _taskType,
      puzzleType: _puzzleType,
      difficulty: _difficulty,
      isActive: widget.alarm?.isActive ?? true,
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
                  Text('Set Alarm',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time Picker
                    GestureDetector(
                      onTap: _pickTime,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 30),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF6C63FF).withOpacity(0.4),
                              blurRadius: 16,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              _selectedTime.format(context),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -2,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.touch_app,
                                  color: Colors.white60, size: 14),
                                SizedBox(width: 4),
                                Text('Tap to change time',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 13,
                                  )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Alarm Name
                    _sectionTitle('Alarm Name', Icons.label_outline),
                    SizedBox(height: 10),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(
                        color: Color(0xFF1A1A2E),
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'e.g. Morning Workout',
                        hintStyle: TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Color(0xFF6C63FF), width: 2),
                        ),
                        prefixIcon: Icon(Icons.alarm,
                          color: Color(0xFF6C63FF)),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Days
                    _sectionTitle('Repeat Days', Icons.calendar_today_outlined),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(7, (i) {
                        final colors = [
                          Color(0xFF6C63FF),
                          Color(0xFF00BFA5),
                          Color(0xFFFF6B6B),
                          Color(0xFFFFB347),
                          Color(0xFF4FC3F7),
                          Color(0xFFE040FB),
                          Color(0xFF69F0AE),
                        ];
                        return GestureDetector(
                          onTap: () => setState(() => _days[i] = !_days[i]),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _days[i]
                                ? colors[i]
                                : Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: _days[i] ? [
                                BoxShadow(
                                  color: colors[i].withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ] : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(_dayNames[i],
                                style: TextStyle(
                                  color: _days[i]
                                    ? Colors.white
                                    : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                )),
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 24),

                    // Task Type
                    _sectionTitle('Wake-up Task', Icons.fitness_center_outlined),
                    SizedBox(height: 10),
                    _buildTaskOption('shake', '📳', 'Phone Shake',
                      'Shake your phone', Color(0xFF6C63FF)),
                    _buildTaskOption('type', '⌨️', 'Text Typing',
                      'Type a phrase', Color(0xFF00BFA5)),
                    _buildTaskOption('qr', '📷', 'QR Code Scan',
                      'Scan a QR code', Color(0xFFFF6B6B)),
                    SizedBox(height: 24),

                    // Puzzle Type
                    _sectionTitle('Puzzle Type', Icons.extension_outlined),
                    SizedBox(height: 10),
                    _buildTaskOption('math', '🔢', 'Math Puzzle',
                      'Solve a math problem', Color(0xFFFFB347)),
                    _buildTaskOption('memory', '🧠', 'Memory Puzzle',
                      'Test your memory', Color(0xFF4FC3F7)),
                    SizedBox(height: 24),

                    // Difficulty
                    _sectionTitle('Difficulty', Icons.speed_outlined),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        _buildDifficulty('easy', '😊', 'Easy', Color(0xFF69F0AE)),
                        SizedBox(width: 10),
                        _buildDifficulty('medium', '😐', 'Medium', Color(0xFFFFB347)),
                        SizedBox(width: 10),
                        _buildDifficulty('hard', '😈', 'Hard', Color(0xFFFF6B6B)),
                      ],
                    ),
                    SizedBox(height: 32),

                    // Save Button
                    Container(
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
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          minimumSize: Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _saveAlarm,
                        child: Text('Save Alarm ✅',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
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

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFF6C63FF), size: 18),
        SizedBox(width: 8),
        Text(title,
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          )),
      ],
    );
  }

  Widget _buildTaskOption(String value, String emoji, String label,
      String subtitle, Color color) {
    final isTask = ['shake', 'type', 'qr'].contains(value);
    final selected = isTask ? _taskType == value : _puzzleType == value;
    return GestureDetector(
      onTap: () => setState(() {
        if (isTask) _taskType = value;
        else _puzzleType = value;
      }),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : Colors.grey.shade200,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ] : [],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected ? color : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji, style: TextStyle(fontSize: 20)),
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    )),
                  Text(subtitle,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    )),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: color, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficulty(String value, String emoji,
      String label, Color color) {
    final selected = _difficulty == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _difficulty = value),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : Colors.grey.shade200,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected ? [
              BoxShadow(
                color: color.withOpacity(0.2),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ] : [],
          ),
          child: Column(
            children: [
              Text(emoji, style: TextStyle(fontSize: 22)),
              SizedBox(height: 4),
              Text(label,
                style: TextStyle(
                  color: selected ? color : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                )),
            ],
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