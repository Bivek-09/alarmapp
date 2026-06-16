import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/alarm_model.dart';

class DatabaseService {
  static const String _userPrefix = 'user_';
  static const String _alarmsKey = 'alarms';

  static Future<UserModel?> getUser(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('$_userPrefix$uid');
    if (data == null) return null;
    return UserModel.fromMap(jsonDecode(data) as Map<String, dynamic>);
  }

  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_userPrefix${user.uid}', jsonEncode(user.toMap()));
  }

  static Future<void> updateUser(UserModel user) async { await saveUser(user); }

  static Future<List<AlarmModel>> getAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_alarmsKey);
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data) as List<dynamic>;
    return list.map((e) => AlarmModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<void> saveAlarm(AlarmModel alarm) async {
    final alarms = await getAlarms();
    final index = alarms.indexWhere((a) => a.id == alarm.id);
    if (index >= 0) {
      alarms[index] = alarm;
    } else {
      alarms.add(alarm);
    }
    await _saveAlarms(alarms);
  }

  static Future<void> deleteAlarm(String id) async {
    final alarms = await getAlarms();
    alarms.removeWhere((a) => a.id == id);
    await _saveAlarms(alarms);
  }

  static Future<void> _saveAlarms(List<AlarmModel> alarms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_alarmsKey, jsonEncode(alarms.map((a) => a.toMap()).toList()));
  }
}