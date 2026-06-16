import 'package:flutter/foundation.dart';
import 'package:alarm/alarm.dart';
import '../models/alarm_model.dart';
import '../service/database_service.dart';
import '../service/platform_permissions.dart';

class AlarmProvider extends ChangeNotifier {
  List<AlarmModel> _alarms = [];
  bool _isRinging = false;
  AlarmModel? _ringingAlarm;

  List<AlarmModel> get alarms => _alarms;
  bool get isRinging => _isRinging;
  AlarmModel? get ringingAlarm => _ringingAlarm;

  AlarmProvider() {
    _loadAlarms();
    _listenForAlarms();
  }

  Future<void> _loadAlarms() async {
    _alarms = await DatabaseService.getAlarms();
    notifyListeners();
  }

  void _listenForAlarms() {
    Alarm.ringing.listen((alarmSet) async {
      for (final alarm in alarmSet.alarms) {
        final matchingAlarm =
            _alarms.where((a) => a.alarmId == alarm.id).firstOrNull;
        if (matchingAlarm != null && matchingAlarm.isEnabled) {
          // Acquire wake lock to keep device awake during alarm playback
          await PlatformPermissions.acquireWakeLock();
          _isRinging = true;
          _ringingAlarm = matchingAlarm;
          notifyListeners();
        }
      }
    });
  }

  String? _getAlarmAudioPath(String ringtonePath) {
    if (ringtonePath == 'device_default') return null;
    return ringtonePath;
  }

  DateTime _nextScheduledTime(AlarmModel alarm, {DateTime? from}) {
    final now = from ?? DateTime.now();
    final base = alarm.scheduledTime;

    if (alarm.repeatDays.isEmpty) {
      var next = DateTime(
        now.year,
        now.month,
        now.day,
        base.hour,
        base.minute,
      );
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      return next;
    }

    for (var daysAhead = 0; daysAhead <= 7; daysAhead++) {
      final candidateDay = now.add(Duration(days: daysAhead));
      final repeatIndex = candidateDay.weekday - 1;
      if (!alarm.repeatDays.contains(repeatIndex)) continue;

      final candidate = DateTime(
        candidateDay.year,
        candidateDay.month,
        candidateDay.day,
        base.hour,
        base.minute,
      );
      if (candidate.isAfter(now)) return candidate;
    }

    return DateTime(
      now.year,
      now.month,
      now.day,
      base.hour,
      base.minute,
    ).add(const Duration(days: 1));
  }

  Future<void> scheduleAlarm(AlarmModel alarm) async {
    final scheduledAlarm = alarm.copyWith(
      scheduledTime: _nextScheduledTime(alarm),
      isEnabled: true,
    );
    final audioPath = _getAlarmAudioPath(scheduledAlarm.ringtonePath);
    final alarmSettings = AlarmSettings(
      id: scheduledAlarm.alarmId,
      dateTime: scheduledAlarm.scheduledTime,
      assetAudioPath: audioPath,
      loopAudio: true,
      vibrate: true,
      warningNotificationOnKill: defaultTargetPlatform == TargetPlatform.iOS,
      androidFullScreenIntent: true,
      volumeSettings:
          const VolumeSettings.fixed(volume: 1.0, volumeEnforced: true),
      notificationSettings: const NotificationSettings(
        title: 'Get Up!',
        body: 'Time to wake up! Complete the quiz to stop the alarm.',
        stopButton: 'Snooze',
        icon: 'notification_icon',
      ),
    );
    await Alarm.set(alarmSettings: alarmSettings);
    final existingIndex = _alarms.indexWhere((a) => a.id == scheduledAlarm.id);
    if (existingIndex >= 0) {
      _alarms[existingIndex] = scheduledAlarm;
    } else {
      _alarms.add(scheduledAlarm);
    }
    await DatabaseService.saveAlarm(scheduledAlarm);
    notifyListeners();
  }

  Future<void> cancelAlarm(String alarmId) async {
    final alarm = _alarms.firstWhere((a) => a.id == alarmId);
    await Alarm.stop(alarm.alarmId);
    _alarms.removeWhere((a) => a.id == alarmId);
    await DatabaseService.deleteAlarm(alarmId);
    notifyListeners();
  }

  Future<void> toggleAlarm(String alarmId) async {
    final index = _alarms.indexWhere((a) => a.id == alarmId);
    if (index < 0) return;
    final alarm = _alarms[index];
    final updated = alarm.copyWith(isEnabled: !alarm.isEnabled);
    if (updated.isEnabled) {
      await scheduleAlarm(updated);
    } else {
      await Alarm.stop(alarm.alarmId);
      _alarms[index] = updated;
      await DatabaseService.saveAlarm(updated);
    }
    notifyListeners();
  }

  void stopRinging() {
    final alarm = _ringingAlarm;
    if (alarm != null) {
      Alarm.stop(alarm.alarmId);
      if (alarm.repeatDays.isEmpty) {
        final index = _alarms.indexWhere((a) => a.id == alarm.id);
        final disabled = alarm.copyWith(isEnabled: false);
        if (index >= 0) _alarms[index] = disabled;
        DatabaseService.saveAlarm(disabled);
      } else {
        scheduleAlarm(alarm);
      }
    }
    _isRinging = false;
    _ringingAlarm = null;
    // Release wake lock when alarm stops
    PlatformPermissions.releaseWakeLock();
    notifyListeners();
  }

  Future<void> snoozeRinging(
      [Duration duration = const Duration(minutes: 5)]) async {
    final alarm = _ringingAlarm;
    if (alarm == null) return;

    await Alarm.stop(alarm.alarmId);
    final snoozed = alarm.copyWith(
      scheduledTime: DateTime.now().add(duration),
      isEnabled: true,
    );
    _isRinging = false;
    _ringingAlarm = null;
    await PlatformPermissions.releaseWakeLock();
    await scheduleAlarm(snoozed);
  }
}
