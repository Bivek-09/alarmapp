import 'dart:io' show Platform;
import 'package:flutter/services.dart';

class PickedRingtone {
  const PickedRingtone({required this.path, required this.name});

  final String path;
  final String name;
}

/// Service to manage Android-specific alarm permissions via MethodChannel.
class PlatformPermissions {
  static const _channel = MethodChannel('com.example.getup/alarm_permissions');

  /// Returns whether the app has exact alarm scheduling permission (Android 12+).
  static Future<bool> isExactAlarmGranted() async {
    if (!Platform.isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>('isExactAlarmGranted') ?? true;
    } on MissingPluginException {
      return true;
    }
  }

  /// Opens system settings to request SCHEDULE_EXACT_ALARM permission.
  static Future<void> requestExactAlarm() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestExactAlarm');
    } on MissingPluginException {
      // no-op
    }
  }

  /// Returns whether battery optimization is disabled for the app.
  static Future<bool> isBatteryOptimizationDisabled() async {
    if (!Platform.isAndroid) return true;
    try {
      return await _channel
              .invokeMethod<bool>('isBatteryOptimizationDisabled') ??
          true;
    } on MissingPluginException {
      return true;
    }
  }

  /// Opens system settings to disable battery optimization for the app.
  static Future<void> openBatteryOptimizationSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('openBatteryOptimizationSettings');
    } on MissingPluginException {
      // no-op
    }
  }

  /// Acquires a partial wake lock to keep the device awake during the alarm.
  static Future<void> acquireWakeLock() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('acquireWakeLock');
    } on MissingPluginException {
      // no-op
    }
  }

  /// Releases the wake lock.
  static Future<void> releaseWakeLock() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('releaseWakeLock');
    } on MissingPluginException {
      // no-op
    }
  }

  static Future<PickedRingtone?> pickRingtone() async {
    if (!Platform.isAndroid) return null;
    try {
      final result = await _channel.invokeMapMethod<String, String>(
        'pickAudioFile',
      );
      if (result == null) return null;
      final path = result['path'];
      final name = result['name'];
      if (path == null || name == null) return null;
      return PickedRingtone(path: path, name: name);
    } on MissingPluginException {
      return null;
    }
  }

  static Future<bool> previewRingtone(String path) async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'previewRingtone',
            {'path': path},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> stopRingtonePreview() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('stopRingtonePreview');
    } on MissingPluginException {
      // no-op
    }
  }
}
