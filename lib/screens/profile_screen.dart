import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/user_profile_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../models/user_model.dart';
import '../models/quote_model.dart';
import '../l10n/app_localization.dart';
import '../main.dart';
import 'quiz_selection_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();
    final lang = context.watch<LanguageProvider>();
    final t = AppLocalizations.of(context).translate;
    final user = profile.userModel;
    final isBiblical = user.quizType == QuizType.biblical;
    final quotes = isBiblical
        ? (lang.isNepali ? Quote.biblicalQuotesNe : Quote.biblicalQuotes)
        : (lang.isNepali ? Quote.secularQuotesNe : Quote.secularQuotes);
    // Use current day as a deterministic seed so the quote changes daily,
    // not on every language switch. The same index picks the same quote
    // from whichever language list is active.
    final daySeed = DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final dailyQuote = quotes[daySeed % quotes.length];

    return Scaffold(
      appBar: AppBar(title: Text(t('profile'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile avatar section with gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [GetUpApp.primaryBlue, GetUpApp.lightBlue],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: GetUpApp.primaryBlue.withValues(alpha: 0.35),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => profile.pickImage(ImageSource.gallery),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white.withValues(alpha: 0.3),
                          backgroundImage: profile.profileImage != null
                              ? FileImage(profile.profileImage!)
                              : null,
                          child: profile.profileImage == null
                              ? const Icon(Icons.person,
                                  size: 50, color: Colors.white)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt,
                                color: GetUpApp.primaryBlue, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(user.displayName ?? t('user'),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Daily quote card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color ?? Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: GetUpApp.primaryBlue.withValues(alpha: 0.15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: GetUpApp.primaryBlue.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isBiblical ? Icons.menu_book : Icons.lightbulb,
                      color: isBiblical ? GetUpApp.primaryBlue : Colors.orange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(dailyQuote.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : GetUpApp.darkBlue)),
                  if (dailyQuote.reference != null) ...[
                    const SizedBox(height: 8),
                    Text(dailyQuote.reference!,
                        style: TextStyle(
                            color: GetUpApp.primaryBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Settings cards
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.language,
                          color: GetUpApp.primaryBlue, size: 22),
                    ),
                    title: Text(t('language'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(lang.isNepali ? 'नेपाली' : 'English'),
                    trailing: Switch(
                      value: lang.isNepali,
                      onChanged: (val) => lang.setLanguage(val ? 'ne' : 'en'),
                    ),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, _) {
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            themeProvider.isDarkMode
                                ? Icons.light_mode
                                : Icons.dark_mode,
                            color: GetUpApp.primaryBlue,
                            size: 22,
                          ),
                        ),
                        title: const Text('Theme',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                            themeProvider.isDarkMode ? 'Dark' : 'Light'),
                        trailing: Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (_) => themeProvider.toggleTheme(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.quiz,
                          color: GetUpApp.primaryBlue, size: 22),
                    ),
                    title: Text(t('quiz_type'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(isBiblical ? t('biblical') : t('secular')),
                    trailing: const Icon(Icons.chevron_right, color: GetUpApp.primaryBlue),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const QuizSelectionScreen())),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.speed,
                          color: GetUpApp.primaryBlue, size: 22),
                    ),
                    title: Text(t('difficulty'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(t(user.difficulty.name)),
                    trailing: const Icon(Icons.chevron_right, color: GetUpApp.primaryBlue),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const QuizSelectionScreen())),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}