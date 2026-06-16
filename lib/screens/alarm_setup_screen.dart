import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/alarm_model.dart';
import '../providers/alarm_provider.dart';
import '../service/platform_permissions.dart';
import '../l10n/app_localization.dart';
import '../main.dart';

class AlarmSetupScreen extends StatefulWidget {
  const AlarmSetupScreen({super.key});

  @override
  State<AlarmSetupScreen> createState() => _AlarmSetupScreenState();
}

class _AlarmSetupScreenState extends State<AlarmSetupScreen> {
  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 0);
  final _titleController = TextEditingController(text: 'Wake Up');
  final Set<int> _repeatDays = {};
  String _selectedRingtone = 'assets/audio/sample1.wav';
  String _selectedRingtoneName = 'classic_alarm';
  bool _isPickingRingtone = false;
  bool _isPreviewingRingtone = false;

  static const _ringtoneOptions = [
    ('classic_alarm', 'assets/audio/sample1.wav'),
    ('gentle_wake', 'assets/audio/sample2.flac'),
    ('morning_birds', 'assets/audio/sample3.wav'),
    
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context).translate;
    return Scaffold(
      appBar: AppBar(title: Text(t('set_alarm'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time picker with gradient
            Center(
              child: GestureDetector(
                onTap: _pickTime,
                child: BlueGradientBox(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
                  borderRadius: BorderRadius.circular(30),
                  child: Text(_selectedTime.format(context),
                      style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Alarm label
            const Text('Alarm Label',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: GetUpApp.darkBlue)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.label),
                  hintText: 'Enter alarm name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16))),
            ),
            const SizedBox(height: 28),
            // Repeat days
            const Text('Repeat',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: GetUpApp.darkBlue)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (i) {
                final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                final selected = _repeatDays.contains(i);
                return ChoiceChip(
                  label: Text(days[i],
                      style: TextStyle(
                          color: selected ? Colors.white : GetUpApp.primaryBlue,
                          fontWeight: FontWeight.w600)),
                  selected: selected,
                  onSelected: (val) => setState(
                      () => val ? _repeatDays.add(i) : _repeatDays.remove(i)),
                  selectedColor: GetUpApp.primaryBlue,
                  backgroundColor: GetUpApp.primaryBlue.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: selected ? GetUpApp.primaryBlue : GetUpApp.primaryBlue.withValues(alpha: 0.3),
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                );
              }),
            ),
            const SizedBox(height: 28),
            // Ringtone selection
            const Text('Ringtone',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: GetUpApp.darkBlue)),
            const SizedBox(height: 12),
            ..._ringtoneOptions.map((r) => _RingtoneTile(
                  name: t(r.$1),
                  isSelected: _selectedRingtone == r.$2,
                  onTap: () => setState(() {
                    _selectedRingtone = r.$2;
                    _selectedRingtoneName = r.$1;
                  }),
                )),
            if (!_ringtoneOptions.any((r) => r.$2 == _selectedRingtone))
              _RingtoneTile(
                name: _selectedRingtoneName,
                subtitle: t('custom_ringtone'),
                isSelected: true,
                onTap: null,
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPickingRingtone ? null : _pickCustomRingtone,
                    icon: _isPickingRingtone
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.library_music_outlined),
                    label: Text(t('add_your_ringtone')),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _isPreviewingRingtone ? null : () => _previewRingtone(),
                  icon: _isPreviewingRingtone
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.play_arrow_rounded),
                  label: Text(t('preview')),
                ),
              ],
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveAlarm,
                icon: const Icon(Icons.alarm_add),
                label: Text(t('save_alarm')),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final time =
        await showTimePicker(context: context, initialTime: _selectedTime,
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: GetUpApp.primaryBlue,
                    brightness: Brightness.light,
                  ),
                ),
                child: child!,
              );
            });
    if (time != null) setState(() => _selectedTime = time);
  }

  @override
  void dispose() {
    PlatformPermissions.stopRingtonePreview();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomRingtone() async {
    setState(() => _isPickingRingtone = true);
    final picked = await PlatformPermissions.pickRingtone();
    if (!mounted) return;
    setState(() => _isPickingRingtone = false);

    if (picked == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).translate('no_ringtone_selected'))),
      );
      return;
    }

    setState(() {
      _selectedRingtone = picked.path;
      _selectedRingtoneName = picked.name;
    });
    await _previewRingtone(showFailure: true);
  }

  Future<void> _previewRingtone({bool showFailure = true}) async {
    setState(() => _isPreviewingRingtone = true);
    final didPlay =
        await PlatformPermissions.previewRingtone(_selectedRingtone);
    if (!mounted) return;

    if (!didPlay && showFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).translate('preview_failed'))),
      );
    }

    await Future<void>.delayed(const Duration(seconds: 8));
    if (!mounted) return;
    setState(() => _isPreviewingRingtone = false);
  }

  Future<void> _saveAlarm() async {
    final alarmProvider = context.read<AlarmProvider>();
    await PlatformPermissions.stopRingtonePreview();
    final now = DateTime.now();
    var scheduledTime = DateTime(
        now.year, now.month, now.day, _selectedTime.hour, _selectedTime.minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    final alarm = AlarmModel(
      title: _titleController.text.isEmpty ? 'Wake Up' : _titleController.text,
      scheduledTime: scheduledTime,
      repeatDays: _repeatDays.toList(),
      ringtonePath: _selectedRingtone,
      ringtoneName: _selectedRingtoneName,
    );
    await alarmProvider.scheduleAlarm(alarm);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context).translate('alarm_set_success')),
          ],
        ),
        backgroundColor: GetUpApp.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _RingtoneTile extends StatelessWidget {
  final String name;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback? onTap;

  const _RingtoneTile({
    required this.name,
    this.subtitle,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected ? GetUpApp.primaryBlue.withValues(alpha: 0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? GetUpApp.primaryBlue : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: isSelected ? GetUpApp.primaryBlue : Colors.grey[400],
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? GetUpApp.primaryBlue : Colors.grey[800])),
                      if (subtitle != null)
                        Text(subtitle!,
                            style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: GetUpApp.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 14),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}