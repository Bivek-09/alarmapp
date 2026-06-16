import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/todo_models.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class TodoProvider extends ChangeNotifier {
  List<TodoModel> _todos = [];
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  List<TodoModel> get todos => _todos;

  TodoProvider() {
    _initNotifications();
    _loadTodos();
  }

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    await _notifications.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('todos');
    if (data != null) {
      final List<dynamic> list = jsonDecode(data) as List<dynamic>;
      _todos = list.map((e) => TodoModel.fromMap(e as Map<String, dynamic>)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_todos.map((t) => t.toMap()).toList());
    await prefs.setString('todos', data);
  }

  Future<void> addTodo(TodoModel todo) async {
    _todos.insert(0, todo);
    await _saveTodos();

    if (todo.reminderTime != null) {
      const androidDetails = AndroidNotificationDetails(
        'todo_channel', 'Task Reminders',
        channelDescription: 'Reminders for your to-do items',
        importance: Importance.high, priority: Priority.high,
        playSound: true, enableVibration: true,
      );
      const iosDetails = DarwinNotificationDetails(presentAlert: true, presentSound: true, presentBadge: true);
      await _notifications.zonedSchedule(
        id: todo.id.hashCode,
        title: 'Task Reminder',
        body: todo.title,
        scheduledDate: tz.TZDateTime.from(todo.reminderTime!, tz.local),
        notificationDetails: const NotificationDetails(android: androidDetails, iOS: iosDetails),
        androidScheduleMode: AndroidScheduleMode.alarmClock,
      );
    }
    notifyListeners();
  }

  void toggleTodo(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index >= 0) {
      _todos[index] = _todos[index].copyWith(isCompleted: !_todos[index].isCompleted);
      _saveTodos();
      notifyListeners();
    }
  }

  void removeTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    _saveTodos();
    notifyListeners();
  }
}