import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/alarm_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/language_provider.dart';
import '../models/user_model.dart';
import '../models/quote_model.dart';
import '../l10n/app_localization.dart';
import '../main.dart';

class AlarmQuizScreen extends StatefulWidget {
  const AlarmQuizScreen({super.key});

  @override
  State<AlarmQuizScreen> createState() => _AlarmQuizScreenState();
}

class _AlarmQuizScreenState extends State<AlarmQuizScreen> {
  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final t = AppLocalizations.of(context).translate;
    if (quiz.quizCompleted) return _buildResultScreen(context, quiz);
    if (quiz.isQuizActive) return _buildQuizScreen(context, quiz);
    return Scaffold(
        appBar: AppBar(title: Text(t('quiz'))),
        body: const Center(
            child: CircularProgressIndicator(color: GetUpApp.primaryBlue)));
  }

  Widget _buildQuizScreen(BuildContext context, QuizProvider quiz) {
    final t = AppLocalizations.of(context).translate;
    final question = quiz.currentQuestion;
    final answered = quiz.selectedAnswerIndex != null;
    final letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      appBar: AppBar(
        title: Text(t('answer_to_stop_alarm')),
        backgroundColor: GetUpApp.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [GetUpApp.primaryBlue, Colors.white],
            stops: [0.0, 0.3],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                child: LinearProgressIndicator(
                  value: (quiz.currentIndex + 1) / quiz.currentQuestions.length,
                  backgroundColor: Colors.transparent,
                  color: Colors.white,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                  t('question_of')
                      .replaceAll('{current}', '${quiz.currentIndex + 1}')
                      .replaceAll('{total}', '${quiz.currentQuestions.length}'),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
              const SizedBox(height: 32),
              // Question card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: GetUpApp.primaryBlue.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Text(question.question,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: GetUpApp.darkBlue)),
              ),
              const SizedBox(height: 24),
              // Options
              ...List.generate(question.options.length, (i) {
                Color? bgColor;
                Color? textColor;
                IconData? trailingIcon;
                if (answered) {
                  if (i == question.correctIndex) {
                    bgColor = const Color(0xFFE8F5E9);
                    textColor = const Color(0xFF2E7D32);
                    trailingIcon = Icons.check_circle;
                  } else if (i == quiz.selectedAnswerIndex) {
                    bgColor = const Color(0xFFFFEBEE);
                    textColor = const Color(0xFFC62828);
                    trailingIcon = Icons.cancel;
                  }
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: bgColor ?? Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    elevation: answered ? 0 : 1,
                    shadowColor: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                    child: InkWell(
                      onTap: answered ? null : () => quiz.submitAnswer(i),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: answered
                                ? (textColor ?? Colors.grey[300]!)
                                : (quiz.selectedAnswerIndex == i
                                    ? GetUpApp.primaryBlue
                                    : Colors.grey[300]!),
                            width: answered && i == quiz.selectedAnswerIndex ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: answered && i == question.correctIndex
                                    ? const Color(0xFF2E7D32)
                                    : (answered && i == quiz.selectedAnswerIndex
                                        ? const Color(0xFFC62828)
                                        : GetUpApp.primaryBlue.withValues(alpha: 0.1)),
                              ),
                              child: Center(
                                  child: Text(letters[i],
                                      style: TextStyle(
                                          color: answered
                                              ? Colors.white
                                              : GetUpApp.primaryBlue,
                                          fontWeight: FontWeight.bold))),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Text(question.options[i],
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: textColor ?? Colors.grey[800])),
                            ),
                            if (trailingIcon != null)
                              Icon(trailingIcon, color: textColor, size: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              if (answered)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => quiz.nextQuestion(),
                    icon: Icon(quiz.isLastQuestion
                        ? Icons.checklist
                        : Icons.arrow_forward),
                    label: Text(
                        quiz.isLastQuestion ? t('see_results') : t('next_question')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen(BuildContext context, QuizProvider quiz) {
    final profile = context.watch<UserProfileProvider>();
    final user = profile.userModel;
    final lang = context.watch<LanguageProvider>();
    final t = AppLocalizations.of(context).translate;
    final passed = quiz.quizPassed;
    // Same day-based quote as profile screen
    final isBiblical = user.quizType == QuizType.biblical;
    final quotes = isBiblical
        ? (lang.isNepali ? Quote.biblicalQuotesNe : Quote.biblicalQuotes)
        : (lang.isNepali ? Quote.secularQuotesNe : Quote.secularQuotes);
    final daySeed = DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final dailyQuote = quotes[daySeed % quotes.length];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: passed
                ? [const Color(0xFF1B5E20), GetUpApp.darkBlue, Colors.white]
                : [Colors.orange[800]!, GetUpApp.darkBlue, Colors.white],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  child: Icon(
                      passed ? Icons.celebration : Icons.replay,
                      size: 56, color: Colors.white),
                ),
                const SizedBox(height: 24),
                Text(passed ? t('you_passed') : t('try_again'),
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                      t('correct_count')
                          .replaceAll('{correct}', '${quiz.correctAnswers}'),
                      style: const TextStyle(
                          fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 32),
                if (passed) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          isBiblical ? Icons.menu_book : Icons.lightbulb,
                          color: isBiblical ? GetUpApp.primaryBlue : Colors.orange,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          dailyQuote.text,
                          style: TextStyle(
                              fontSize: 16,
                              color: isBiblical ? GetUpApp.darkBlue : Colors.orange[800],
                              fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                        ),
                        if (dailyQuote.reference != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            dailyQuote.reference!,
                            style: TextStyle(
                                fontSize: 13,
                                color: GetUpApp.primaryBlue,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (user.displayName != null)
                    Text(t('great_work').replaceAll('{name}', user.displayName!),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AlarmProvider>().stopRinging();
                        quiz.resetQuiz();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: GetUpApp.primaryBlue,
                        elevation: 8,
                      ),
                      child: Text(t('done'),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      t('need_3_correct'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final user = context.read<UserProfileProvider>().userModel;
                        final languageCode =
                            context.read<LanguageProvider>().locale.languageCode;
                        quiz.startQuiz(user.quizType, user.difficulty,
                            languageCode: languageCode);
                      },
                      icon: const Icon(Icons.replay, color: Colors.white),
                      label: Text(t('try_again'),
                          style: const TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}