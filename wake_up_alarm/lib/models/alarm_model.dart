class AlarmModel {
  final int id;
  final DateTime time;
  final List<bool> days;
  final String taskType;
  final String puzzleType;
  final String difficulty;
  final String name;
  bool isActive;

  AlarmModel({
    required this.id,
    required this.time,
    required this.days,
    required this.taskType,
    required this.puzzleType,
    this.difficulty = 'medium',
    this.name = 'My Alarm',
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'time': time.toIso8601String(),
      'days': days.join(','),
      'taskType': taskType,
      'puzzleType': puzzleType,
      'difficulty': difficulty,
      'name': name,
      'isActive': isActive,
    };
  }

  factory AlarmModel.fromMap(Map<String, dynamic> map) {
    return AlarmModel(
      id: map['id'],
      time: DateTime.parse(map['time']),
      days: map['days'].split(',').map<bool>((e) => e == 'true').toList(),
      taskType: map['taskType'],
      puzzleType: map['puzzleType'],
      difficulty: map['difficulty'] ?? 'medium',
      name: map['name'] ?? 'My Alarm',
      isActive: map['isActive'],
    );
  }
}