import 'package:flutter/foundation.dart';
import '../models/quiz_model.dart';
import '../models/user_model.dart';

class QuizProvider extends ChangeNotifier {
  List<QuizQuestion> _currentQuestions = [];
  int _currentIndex = 0;
  int _correctAnswers = 0;
  bool _isQuizActive = false;
  bool _quizCompleted = false;
  bool _quizPassed = false;
  int? _selectedAnswerIndex;

  List<QuizQuestion> get currentQuestions => _currentQuestions;
  int get currentIndex => _currentIndex;
  int get correctAnswers => _correctAnswers;
  bool get isQuizActive => _isQuizActive;
  bool get quizCompleted => _quizCompleted;
  bool get quizPassed => _quizPassed;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  QuizQuestion get currentQuestion => _currentQuestions[_currentIndex];
  bool get isLastQuestion => _currentIndex >= _currentQuestions.length - 1;

  void startQuiz(QuizType type, QuizDifficulty difficulty,
      {String languageCode = 'en'}) {
    _currentQuestions =
        QuizManager.getQuestions(type, difficulty, languageCode: languageCode);
    _currentIndex = 0;
    _correctAnswers = 0;
    _isQuizActive = true;
    _quizCompleted = false;
    _quizPassed = false;
    _selectedAnswerIndex = null;
    notifyListeners();
  }

  bool submitAnswer(int selectedIndex) {
    _selectedAnswerIndex = selectedIndex;
    final isCorrect = selectedIndex == _currentQuestions[_currentIndex].correctIndex;
    if (isCorrect) _correctAnswers++;
    notifyListeners();
    return isCorrect;
  }

  void nextQuestion() {
    if (_currentIndex < _currentQuestions.length - 1) {
      _currentIndex++;
      _selectedAnswerIndex = null;
      notifyListeners();
    } else {
      _quizCompleted = true;
      _quizPassed = _correctAnswers >= 3;
      _isQuizActive = false;
      notifyListeners();
    }
  }

  void resetQuiz() {
    _currentQuestions = [];
    _currentIndex = 0;
    _correctAnswers = 0;
    _isQuizActive = false;
    _quizCompleted = false;
    _quizPassed = false;
    _selectedAnswerIndex = null;
    notifyListeners();
  }
}
