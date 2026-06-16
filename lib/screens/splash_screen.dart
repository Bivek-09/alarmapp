import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz_model.dart';
import '../providers/user_profile_provider.dart';
import '../main.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeIn));
    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.elasticOut));
    _animController.forward();
    _initialize();
  }

  Future<void> _initialize() async {
    // Load quizzes and initialize user profile
    await Future.wait([
      QuizManager.loadQuizzes(),
      context.read<UserProfileProvider>().initialize(),
    ]);

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final profile = context.read<UserProfileProvider>();

    if (profile.onboardingComplete) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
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
              Colors.white,
            ],
            stops: [0.0, 0.3, 0.6, 0.85, 1.0],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Colors.white, Color(0xFFE3F2FD)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: GetUpApp.primaryBlue.withValues(alpha: 0.35),
                          blurRadius: 40,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.alarm_on_rounded,
                            size: 72, color: GetUpApp.primaryBlue),
                        SizedBox(height: 4),
                        Text('Get Up!',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: GetUpApp.darkBlue,
                                letterSpacing: 2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                  const Text('Wake up. Quiz up. Show up.',
                      style: TextStyle(
                          fontSize: 18,
                          color: GetUpApp.primaryBlue,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          GetUpApp.primaryBlue.withValues(alpha: 0.5)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}