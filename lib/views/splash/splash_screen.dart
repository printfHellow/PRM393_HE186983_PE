import 'package:flutter/material.dart';
import '../../data/implementations/local/app_database.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // Dùng AppDatabase.getSetting() thay vì SharedPreferences
    final value = await AppDatabase.instance.getSetting('hasSeenOnboarding');
    final hasSeenOnboarding = value == 'true';

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      hasSeenOnboarding ? '/main' : '/onboarding',
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFE67E22);
    return Scaffold(
      backgroundColor: primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Text('🍲', style: TextStyle(fontSize: 80)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sổ tay Mâm cỗ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Gìn giữ hương vị gia đình',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
