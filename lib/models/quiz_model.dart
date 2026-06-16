import 'dart:convert';
import 'package:flutter/services.dart';
import 'user_model.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final String? questionNe;
  final List<String>? optionsNe;
  final int correctIndex;

  QuizQuestion(
      {required this.question,
      required this.options,
      this.questionNe,
      this.optionsNe,
      required this.correctIndex});

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'questionNe': questionNe,
        'optionsNe': optionsNe,
        'correctIndex': correctIndex,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        questionNe: json['questionNe'] as String?,
        optionsNe: json['optionsNe'] == null
            ? null
            : List<String>.from(json['optionsNe'] as List),
        correctIndex: json['correctIndex'] as int,
      );

  QuizQuestion localized(String languageCode) {
    if (languageCode != 'ne' || questionNe == null || optionsNe == null) {
      return this;
    }
    return QuizQuestion(
      question: questionNe!,
      options: optionsNe!,
      questionNe: questionNe,
      optionsNe: optionsNe,
      correctIndex: correctIndex,
    );
  }
}

class QuizManager {
  static List<QuizQuestion> _biblicalEasy = [];
  static List<QuizQuestion> _biblicalMedium = [];
  static List<QuizQuestion> _biblicalHard = [];
  static List<QuizQuestion> _secularEasy = [];
  static List<QuizQuestion> _secularMedium = [];
  static List<QuizQuestion> _secularHard = [];

  static Future<void> loadQuizzes() async {
    _biblicalEasy = await _load('assets/quizzes/biblical_easy.json');
    _biblicalMedium = await _load('assets/quizzes/biblical_medium.json');
    _biblicalHard = await _load('assets/quizzes/biblical_hard.json');
    _secularEasy = await _load('assets/quizzes/secular_easy.json');
    _secularMedium = await _load('assets/quizzes/secular_medium.json');
    _secularHard = await _load('assets/quizzes/secular_hard.json');
  }

  static Future<List<QuizQuestion>> _load(String path) async {
    final jsonStr = await rootBundle.loadString(path);
    final List<dynamic> list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static List<QuizQuestion> getQuestions(
      QuizType type, QuizDifficulty difficulty,
      {String languageCode = 'en'}) {
    List<QuizQuestion> pool;
    switch (type) {
      case QuizType.biblical:
        switch (difficulty) {
          case QuizDifficulty.easy:
            pool = List.from(_biblicalEasy);
            break;
          case QuizDifficulty.medium:
            pool = List.from(_biblicalMedium);
            break;
          case QuizDifficulty.hard:
            pool = List.from(_biblicalHard);
            break;
        }
      case QuizType.secular:
        switch (difficulty) {
          case QuizDifficulty.easy:
            pool = List.from(_secularEasy);
            break;
          case QuizDifficulty.medium:
            pool = List.from(_secularMedium);
            break;
          case QuizDifficulty.hard:
            pool = List.from(_secularHard);
            break;
        }
    }
    pool.shuffle();
    return pool.take(5).map((q) => q.localized(languageCode)).toList();
  }
}
