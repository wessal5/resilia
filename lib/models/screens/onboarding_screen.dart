import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../user_settings.dart';
import '../../core/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final StorageService storage = StorageService();

  bool _canStart = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() {
      setState(() {
        _canStart = _nameCtrl.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await storage.init();
    final settings = UserSettings(name: _nameCtrl.text.trim());
    await storage.saveUserSettings(settings);
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(title: const Text('')),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headline
            Text('Welcome to Resilia!', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              ' Enter your name to track and complete the tasks that matter most to you.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Name input
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Your name',
                hintText: 'Enter your name',
              ),
            ),

            const Spacer(),

            // CTA button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canStart ? _finish : null,
                child: const Text('Start using the app'),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
