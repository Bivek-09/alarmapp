import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alarm_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/language_provider.dart';
import '../models/alarm_model.dart';
import '../l10n/app_localization.dart';
import '../main.dart';
import 'alarm_quiz_screen.dart';
import 'alarm_setup_screen.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context).translate;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('my_alarms')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(Icons.alarm_on_rounded, color: GetUpApp.primaryBlue.withValues(alpha: 0.6)),
          ),
        ],
      ),
      body: Consumer<AlarmProvider>(
        builder: (context, alarmProvider, _) {
          if (alarmProvider.isRinging && alarmProvider.ringingAlarm != null) {
            return _RingingView(alarmProvider: alarmProvider);
          }
          if (alarmProvider.alarms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GetUpApp.primaryBlue.withValues(alpha: 0.08),
                    ),
                    child: Icon(Icons.alarm_off_rounded,
                        size: 60, color: GetUpApp.primaryBlue.withValues(alpha: 0.3)),
                  ),
                  const SizedBox(height: 24),
                  Text(t('no_alarms'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w600, color: GetUpApp.primaryBlue)),
                  const SizedBox(height: 8),
                  Text(t('tap_add_alarm'),
                      style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            itemCount: alarmProvider.alarms.length,
            itemBuilder: (context, index) =>
                _AlarmCard(alarm: alarmProvider.alarms[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AlarmSetupScreen())),
        icon: const Icon(Icons.add),
        label: Text(t('add_alarm')),
      ),
    );
  }
}

class _RingingView extends StatelessWidget {
  final AlarmProvider alarmProvider;
  const _RingingView({required this.alarmProvider});

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    final t = AppLocalizations.of(context).translate;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            GetUpApp.darkBlue,
            GetUpApp.primaryBlue,
            Colors.white,
          ],
          stops: [0.0, 0.4, 1.0],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              child: const Icon(Icons.alarm_on, size: 64, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text(alarmProvider.ringingAlarm?.title ?? 'WAKE UP!',
                style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 12),
            Text(t('complete_quiz_stop_alarm'),
                style: TextStyle(
                    fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final user = context.read<UserProfileProvider>().userModel;
                  final languageCode =
                      context.read<LanguageProvider>().locale.languageCode;
                  quizProvider.startQuiz(user.quizType, user.difficulty,
                      languageCode: languageCode);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AlarmQuizScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: GetUpApp.primaryBlue,
                  elevation: 8,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(t('stop_alarm'),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => alarmProvider.snoozeRinging(),
                icon: const Icon(Icons.snooze, color: Colors.white),
                label: Text(t('snooze_5_min'),
                    style: const TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final AlarmModel alarm;
  const _AlarmCard({required this.alarm});

  @override
  Widget build(BuildContext context) {
    final timeStr = TimeOfDay.fromDateTime(alarm.scheduledTime).format(context);
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final t = AppLocalizations.of(context).translate;
    final repeatText = alarm.repeatDays.isEmpty
        ? t('once')
        : alarm.repeatDays.map((d) => dayNames[d]).join(', ');
    final ringtoneName = t(alarm.ringtoneName) == alarm.ringtoneName
        ? alarm.ringtoneName
        : t(alarm.ringtoneName);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onLongPress: () => context.read<AlarmProvider>().cancelAlarm(alarm.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: alarm.isEnabled
                      ? GetUpApp.primaryBlue.withValues(alpha: 0.1)
                      : Colors.grey[100],
                ),
                child: Icon(
                  alarm.isEnabled ? Icons.alarm_on : Icons.alarm_off,
                  color: alarm.isEnabled ? GetUpApp.primaryBlue : Colors.grey,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(timeStr,
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: alarm.isEnabled
                                    ? GetUpApp.darkBlue
                                    : Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(alarm.title,
                        style: TextStyle(
                            fontSize: 14,
                            color: alarm.isEnabled
                                ? Colors.grey[700]
                                : Colors.grey[500])),
                    Text('$repeatText • $ringtoneName',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              Switch(
                value: alarm.isEnabled,
                onChanged: (_) =>
                    context.read<AlarmProvider>().toggleAlarm(alarm.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}