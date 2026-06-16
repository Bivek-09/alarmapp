import 'package:uuid/uuid.dart';

class AlarmModel {
  final String id;
  final String title;
  final DateTime scheduledTime;
  final List<int> repeatDays;
  final bool isEnabled;
  final String ringtonePath;
  final String ringtoneName;
  final int alarmId;

  AlarmModel({
    String? id,
    required this.title,
    required this.scheduledTime,
    List<int>? repeatDays,
    this.isEnabled = true,
    this.ringtonePath = 'assets/audio/sample1.wav',
    this.ringtoneName = 'Classic Alarm',
    int? alarmId,
  })  : id = id ?? const Uuid().v4(),
        repeatDays = repeatDays ?? [],
        alarmId = alarmId ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'scheduledTime': scheduledTime.toIso8601String(),
        'repeatDays': repeatDays.join(','),
        'isEnabled': isEnabled ? 1 : 0,
        'ringtonePath': ringtonePath,
        'ringtoneName': ringtoneName,
        'alarmId': alarmId,
      };

  factory AlarmModel.fromMap(Map<String, dynamic> map) => AlarmModel(
        id: map['id'] as String,
        title: map['title'] as String,
        scheduledTime: DateTime.parse(map['scheduledTime'] as String),
        repeatDays: (map['repeatDays'] as String?)
                ?.split(',')
                .where((s) => s.isNotEmpty)
                .map(int.parse)
                .toList() ??
            [],
        isEnabled: (map['isEnabled'] as int?) == 1,
        ringtonePath:
            map['ringtonePath'] as String? ?? 'assets/audio/sample1.wav',
        ringtoneName: map['ringtoneName'] as String? ?? 'Classic Alarm',
        alarmId: map['alarmId'] as int? ?? 0,
      );

  AlarmModel copyWith({
    String? title,
    DateTime? scheduledTime,
    List<int>? repeatDays,
    bool? isEnabled,
    String? ringtonePath,
    String? ringtoneName,
  }) =>
      AlarmModel(
        id: id,
        title: title ?? this.title,
        scheduledTime: scheduledTime ?? this.scheduledTime,
        repeatDays: repeatDays ?? this.repeatDays,
        isEnabled: isEnabled ?? this.isEnabled,
        ringtonePath: ringtonePath ?? this.ringtonePath,
        ringtoneName: ringtoneName ?? this.ringtoneName,
        alarmId: alarmId,
      );
}
