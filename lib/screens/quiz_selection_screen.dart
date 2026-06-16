import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';
import '../models/user_model.dart';
import '../l10n/app_localization.dart';
import '../main.dart';

class QuizSelectionScreen extends StatelessWidget {
  const QuizSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();
    final user = profile.userModel;
    final t = AppLocalizations.of(context).translate;

    return Scaffold(
      appBar: AppBar(title: Text(t('quiz_settings'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            const Text('Choose Quiz Type',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
            const SizedBox(height: 8),
            Text(t('quiz_type_help'),
                style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            // Biblical card
            _QuizTypeCard(
              title: t('christian_biblical_quiz'),
              subtitle: t('biblical_quiz_help'),
              icon: Icons.menu_book,
              isSelected: user.quizType == QuizType.biblical,
              iconColor: GetUpApp.primaryBlue,
              onTap: () => profile.setQuizType(QuizType.biblical),
            ),
            const SizedBox(height: 12),
            // Secular card
            _QuizTypeCard(
              title: t('secular_quiz'),
              subtitle: t('secular_quiz_help'),
              icon: Icons.lightbulb,
              isSelected: user.quizType == QuizType.secular,
              iconColor: Colors.orange,
              onTap: () => profile.setQuizType(QuizType.secular),
            ),
            const SizedBox(height: 36),
            // Difficulty section
            const Text('Difficulty Level',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
            const SizedBox(height: 16),
            _DifficultyCard(
              label: t('easy'),
              subtitle: t('easy_help'),
              icon: Icons.sentiment_satisfied,
              isSelected: user.difficulty == QuizDifficulty.easy,
              onTap: () => profile.setDifficulty(QuizDifficulty.easy),
            ),
            const SizedBox(height: 10),
            _DifficultyCard(
              label: t('medium'),
              subtitle: t('medium_help'),
              icon: Icons.auto_awesome,
              isSelected: user.difficulty == QuizDifficulty.medium,
              onTap: () => profile.setDifficulty(QuizDifficulty.medium),
            ),
            const SizedBox(height: 10),
            _DifficultyCard(
              label: t('hard'),
              subtitle: t('hard_help'),
              icon: Icons.local_fire_department,
              isSelected: user.difficulty == QuizDifficulty.hard,
              onTap: () => profile.setDifficulty(QuizDifficulty.hard),
            ),
            const SizedBox(height: 32),
            // Info banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    GetUpApp.primaryBlue.withValues(alpha: 0.1),
                    GetUpApp.lightBlue.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: GetUpApp.primaryBlue.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.info_outline, color: GetUpApp.primaryBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t('choose_wisely'),
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuizTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuizTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? GetUpApp.primaryBlue.withValues(alpha: 0.08) : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? GetUpApp.primaryBlue : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? GetUpApp.primaryBlue.withValues(alpha: 0.1)
                      : Colors.grey[100],
                ),
                child: Icon(icon, size: 28,
                    color: isSelected ? iconColor : Colors.grey),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? GetUpApp.darkBlue : Colors.grey[800])),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: GetUpApp.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? GetUpApp.primaryBlue : Colors.grey;
    return Material(
      color: isSelected ? GetUpApp.primaryBlue.withValues(alpha: 0.06) : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? GetUpApp.primaryBlue : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? GetUpApp.darkBlue : Colors.grey[800])),
                    Text(subtitle,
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
    );
  }
}