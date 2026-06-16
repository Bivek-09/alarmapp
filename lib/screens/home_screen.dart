import 'package:flutter/material.dart';
import 'alarm_screen.dart';
import 'profile_screen.dart';
import 'todo_screen.dart';
import 'quiz_selection_screen.dart';
import '../l10n/app_localization.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    AlarmScreen(),
    QuizSelectionScreen(),
    TodoScreen(),
    ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context).translate;
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              destinations: [
                NavigationDestination(
                    icon: const Icon(Icons.alarm_outlined),
                    selectedIcon: const Icon(Icons.alarm_on),
                    label: t('alarms')),
                NavigationDestination(
                    icon: const Icon(Icons.quiz_outlined),
                    selectedIcon: const Icon(Icons.quiz),
                    label: t('quiz')),
                NavigationDestination(
                    icon: const Icon(Icons.checklist_outlined),
                    selectedIcon: const Icon(Icons.checklist),
                    label: t('tasks')),
                NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: t('profile')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}