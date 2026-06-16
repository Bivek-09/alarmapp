import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo_models.dart';
import '../l10n/app_localization.dart';
import '../main.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context).translate;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('tasks_reminders')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(Icons.checklist_rounded,
                color: GetUpApp.primaryBlue.withValues(alpha: 0.6)),
          ),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, _) {
          if (todoProvider.todos.isEmpty) {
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
                    child: Icon(Icons.checklist_rounded,
                        size: 60,
                        color: GetUpApp.primaryBlue.withValues(alpha: 0.3)),
                  ),
                  const SizedBox(height: 24),
                  Text(t('no_tasks'),
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: GetUpApp.primaryBlue)),
                  const SizedBox(height: 8),
                  Text(t('tap_add_task'),
                      style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            itemCount: todoProvider.todos.length,
            itemBuilder: (context, index) =>
                _TodoCard(todo: todoProvider.todos[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoDialog(context),
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context).translate('add_task')),
      ),
    );
  }

  void _showAddTodoDialog(BuildContext context) {
    final titleController = TextEditingController();
    DateTime? reminderTime;
    final t = AppLocalizations.of(context).translate;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add_task,
                    color: GetUpApp.primaryBlue, size: 22),
              ),
              const SizedBox(width: 12),
              Text(t('add_task'),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
            ],
          ),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: t('task_title'),
                  prefixIcon: const Icon(Icons.task_alt),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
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
                    },
                  );
                  if (time != null) {
                    final now = DateTime.now();
                    reminderTime = DateTime(
                        now.year, now.month, now.day, time.hour, time.minute);
                    if (reminderTime!.isBefore(now)) {
                      reminderTime =
                          reminderTime!.add(const Duration(days: 1));
                    }
                    setState(() {});
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey[300]!),
                    color: Colors.grey[50],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_outlined,
                          color: GetUpApp.primaryBlue, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          reminderTime != null
                              ? 'Reminder set for ${reminderTime!.hour.toString().padLeft(2, '0')}:${reminderTime!.minute.toString().padLeft(2, '0')}'
                              : t('add_reminder'),
                          style: TextStyle(
                            color: reminderTime != null
                                ? GetUpApp.darkBlue
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                      const Icon(Icons.access_time,
                          color: GetUpApp.primaryBlue, size: 22),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t('cancel'),
                  style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  context.read<TodoProvider>().addTodo(
                    TodoModel(
                      title: titleController.text,
                      reminderTime: reminderTime,
                    ),
                  );
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(t('add')),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodoCard extends StatelessWidget {
  final TodoModel todo;
  const _TodoCard({required this.todo});

  @override
  Widget build(BuildContext context) {
    final isCompleted = todo.isCompleted;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Checkbox(
                value: isCompleted,
                onChanged: (_) =>
                    context.read<TodoProvider>().toggleTodo(todo.id),
                activeColor: GetUpApp.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
                checkColor: Colors.white,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            isCompleted ? FontWeight.normal : FontWeight.w600,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: isCompleted
                            ? Colors.grey
                            : GetUpApp.darkBlue,
                      ),
                    ),
                    if (todo.reminderTime != null)
                      Row(
                        children: [
                          Icon(Icons.notifications_active,
                              size: 14, color: GetUpApp.primaryBlue.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Text(
                            '${todo.reminderTime!.hour.toString().padLeft(2, '0')}:${todo.reminderTime!.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                                fontSize: 12,
                                color: GetUpApp.primaryBlue.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (!isCompleted)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.drag_handle,
                      color: GetUpApp.primaryBlue, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}