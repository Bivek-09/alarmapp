import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../service/database_service.dart';

class UserProfileProvider extends ChangeNotifier {
  UserModel _userModel = UserModel(
    uid: 'local_user',
    displayName: '',
    quizType: QuizType.secular,
    difficulty: QuizDifficulty.easy,
    language: 'en',
  );
  File? _profileImage;
  bool _onboardingComplete = false;

  UserModel get userModel => _userModel;
  File? get profileImage => _profileImage;
  bool get onboardingComplete => _onboardingComplete;

  /// Load user from DB and check onboarding status
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    // Load saved user from database
    final user = await DatabaseService.getUser(_userModel.uid);
    if (user != null) {
      _userModel = user;
    }
    notifyListeners();
  }

  /// Mark onboarding as complete and save to prefs
  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    await DatabaseService.saveUser(_userModel);
  }

  void setDisplayName(String name) {
    _userModel = _userModel.copyWith(displayName: name);
    notifyListeners();
  }

  void setQuizType(QuizType type) {
    _userModel = _userModel.copyWith(quizType: type);
    DatabaseService.saveUser(_userModel);
    notifyListeners();
  }

  void setDifficulty(QuizDifficulty difficulty) {
    _userModel = _userModel.copyWith(difficulty: difficulty);
    DatabaseService.saveUser(_userModel);
    notifyListeners();
  }

  void setLanguage(String language) {
    _userModel = _userModel.copyWith(language: language);
    DatabaseService.saveUser(_userModel);
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image =
        await picker.pickImage(source: source, maxWidth: 512, maxHeight: 512);
    if (image != null) {
      _profileImage = File(image.path);
      notifyListeners();
    }
  }
}