import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/user_profile_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../models/user_model.dart';
import '../main.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _pageController = PageController();
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<UserProfileProvider>();
      if (profile.userModel.displayName != null &&
          profile.userModel.displayName!.isNotEmpty) {
        _nameController.text = profile.userModel.displayName!;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() async {
    final profile = context.read<UserProfileProvider>();
    final lang = context.read<LanguageProvider>();
    final currentName = _nameController.text.trim();
    if (currentName.isNotEmpty) {
      profile.setDisplayName(currentName);
    }
    await lang.setLanguage(profile.userModel.language);
    await profile.completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              GetUpApp.darkBlue,
              GetUpApp.primaryBlue,
              GetUpApp.lightBlue,
              Colors.white,
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Step indicator dots
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final isActive = i == _currentStep;
                    final isDone = i < _currentStep;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: isActive ? 32 : 12,
                      height: 12,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: isDone
                            ? Colors.green
                            : (isActive
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.4)),
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentStep = i),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StepProfile(nameController: _nameController),
                    _StepQuizSetup(),
                    _StepConfirm(nameController: _nameController),
                  ],
                ),
              ),
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                          child: const Text('Back', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 16),
                    Expanded(
                      flex: _currentStep == 0 ? 1 : 2,
                      child: ElevatedButton(
                        onPressed: _currentStep < 2 ? _nextStep : _finishOnboarding,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _currentStep == 2 ? Colors.green : Colors.white,
                          foregroundColor: _currentStep == 2 ? Colors.white : GetUpApp.primaryBlue,
                          elevation: 8,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(
                          _currentStep < 2 ? 'Continue' : 'Get Started!',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step 1: Profile picture, Name, Language & Theme
class _StepProfile extends StatelessWidget {
  final TextEditingController nameController;
  const _StepProfile({required this.nameController});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text('Set Up Your Profile',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Add a photo and your name to personalize your experience',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15)),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => profile.pickImage(ImageSource.gallery),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 64,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  backgroundImage: profile.profileImage != null ? FileImage(profile.profileImage!) : null,
                  child: profile.profileImage == null
                      ? const Icon(Icons.person, size: 64, color: Colors.white)
                      : null,
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: GetUpApp.primaryBlue, size: 24),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: TextField(
              controller: nameController,
              onChanged: (v) { if (v.trim().isNotEmpty) profile.setDisplayName(v); },
              decoration: InputDecoration(
                hintText: 'Enter your name',
                prefixIcon: const Icon(Icons.person_outline, color: GetUpApp.primaryBlue),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
              ),
              style: const TextStyle(fontSize: 18, color: GetUpApp.darkBlue),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Choose Language',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 12),
          Consumer<LanguageProvider>(
            builder: (context, lang, _) {
              return Row(
                children: [
                  Expanded(child: _LangButton(
                    label: 'English',
                    isSelected: !lang.isNepali,
                    onTap: () {
                      context.read<UserProfileProvider>().setLanguage('en');
                      lang.setLanguage('en');
                    },
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _LangButton(
                    label: 'नेपाली',
                    isSelected: lang.isNepali,
                    onTap: () {
                      context.read<UserProfileProvider>().setLanguage('ne');
                      lang.setLanguage('ne');
                    },
                  )),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Theme',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 12),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return Row(
                children: [
                  Expanded(child: _LangButton(
                    label: 'Light ☀️',
                    isSelected: !themeProvider.isDarkMode,
                    onTap: () => themeProvider.setThemeMode(ThemeMode.light),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _LangButton(
                    label: 'Dark 🌙',
                    isSelected: themeProvider.isDarkMode,
                    onTap: () => themeProvider.setThemeMode(ThemeMode.dark),
                  )),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _LangButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Center(
          child: Text(label, style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isSelected ? GetUpApp.primaryBlue : Colors.white,
          )),
        ),
      ),
    );
  }
}

/// Step 2: Quiz type + Difficulty
class _StepQuizSetup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();
    final user = profile.userModel;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text('Choose Your Quiz',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Select quiz type and difficulty level for your alarm challenge',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15)),
          const SizedBox(height: 36),
          // Quiz type
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Quiz Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
                const SizedBox(height: 16),
                _OnboardingOption(
                  icon: Icons.menu_book, title: 'Biblical', subtitle: 'Christian & biblical questions',
                  isSelected: user.quizType == QuizType.biblical, iconColor: GetUpApp.primaryBlue,
                  onTap: () => profile.setQuizType(QuizType.biblical),
                ),
                const SizedBox(height: 8),
                _OnboardingOption(
                  icon: Icons.lightbulb, title: 'Secular', subtitle: 'General knowledge questions',
                  isSelected: user.quizType == QuizType.secular, iconColor: Colors.orange,
                  onTap: () => profile.setQuizType(QuizType.secular),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Difficulty
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Difficulty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
                const SizedBox(height: 16),
                _OnboardingOption(
                  icon: Icons.sentiment_satisfied, title: 'Easy', subtitle: 'Simple questions to wake up gently',
                  isSelected: user.difficulty == QuizDifficulty.easy, iconColor: Colors.green,
                  onTap: () => profile.setDifficulty(QuizDifficulty.easy),
                ),
                const SizedBox(height: 8),
                _OnboardingOption(
                  icon: Icons.auto_awesome, title: 'Medium', subtitle: 'Moderate challenge to wake up sharp',
                  isSelected: user.difficulty == QuizDifficulty.medium, iconColor: Colors.orange,
                  onTap: () => profile.setDifficulty(QuizDifficulty.medium),
                ),
                const SizedBox(height: 8),
                _OnboardingOption(
                  icon: Icons.local_fire_department, title: 'Hard', subtitle: 'Tough questions — no snoozing!',
                  isSelected: user.difficulty == QuizDifficulty.hard, iconColor: Colors.red,
                  onTap: () => profile.setDifficulty(QuizDifficulty.hard),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _OnboardingOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final Color iconColor;
  final VoidCallback onTap;
  const _OnboardingOption({
    required this.icon, required this.title, required this.subtitle,
    required this.isSelected, required this.iconColor, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? iconColor.withValues(alpha: 0.08) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? iconColor : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? iconColor : Colors.grey, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? iconColor : Colors.grey[800])),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: iconColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step 3: Review and confirm
class _StepConfirm extends StatelessWidget {
  final TextEditingController nameController;
  const _StepConfirm({required this.nameController});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();
    final user = profile.userModel;
    final lang = context.watch<LanguageProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final hasName = user.displayName != null && user.displayName!.isNotEmpty;
    const quizTypes = ['Biblical', 'Secular'];
    const difficulties = ['Easy', 'Medium', 'Hard'];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text("You're All Set!",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Review your choices and start waking up smarter',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15)),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 30, offset: const Offset(0, 12))],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: GetUpApp.primaryBlue.withValues(alpha: 0.1),
                  backgroundImage: profile.profileImage != null ? FileImage(profile.profileImage!) : null,
                  child: profile.profileImage == null
                      ? const Icon(Icons.person, size: 44, color: GetUpApp.primaryBlue)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(hasName ? user.displayName! : 'Guest User',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: GetUpApp.darkBlue)),
                const SizedBox(height: 16),
                const Divider(),
                _SummaryRow(Icons.quiz_outlined, 'Quiz Type', quizTypes[user.quizType.index],
                    user.quizType == QuizType.biblical ? GetUpApp.primaryBlue : Colors.orange),
                const SizedBox(height: 12),
                _SummaryRow(Icons.speed, 'Difficulty', difficulties[user.difficulty.index],
                    user.difficulty == QuizDifficulty.easy ? Colors.green : (user.difficulty == QuizDifficulty.medium ? Colors.orange : Colors.red)),
                const SizedBox(height: 12),
                _SummaryRow(Icons.language, 'Language', lang.isNepali ? 'नेपाली' : 'English', GetUpApp.primaryBlue),
                const SizedBox(height: 12),
                _SummaryRow(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode, 'Theme',
                    themeProvider.isDarkMode ? 'Dark' : 'Light', GetUpApp.primaryBlue),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _SummaryRow(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500))),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}