import 'package:flutter/material.dart';
import 'models/screens/onboarding_screen.dart';
import 'models/screens/home_screen.dart';
import 'models/screens/domains_screen.dart';
import 'models/screens/todo_screen.dart';
import 'models/screens/add_task_screen.dart';
import 'models/screens/add_reminder_screen.dart';
import 'models/screens/stats_screen.dart';
import 'services/storage_service.dart';
import 'core/theme.dart';

class Resilia extends StatefulWidget {
  @override
  _ResiliaState createState() => _ResiliaState();
}

class _ResiliaState extends State<Resilia> {
  final StorageService storage = StorageService();
  late Future<bool> _onboardedFuture;

  @override
  void initState() {
    super.initState();
    _onboardedFuture = _checkOnboarding();
  }

  Future<bool> _checkOnboarding() async {
    await storage.init();
    return storage.hasSeenOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _onboardedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            theme: appTheme,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        Widget homeScreen;
        if (snapshot.hasError) {
          homeScreen = Scaffold(body: Center(child: Text('Error loading app')));
        } else {
          homeScreen = snapshot.data == true
              ? HomeScreen()
              : OnboardingScreen();
        }

        return MaterialApp(
          title: 'Resilia',
          theme: appTheme,
          home: homeScreen,
          routes: {
            '/home': (_) => HomeScreen(),
            '/domains': (_) => DomainsScreen(),
            '/todo': (_) => TodoScreen(),
            '/add_task': (_) => AddTaskScreen(),
            '/add_reminder': (_) => AddReminderScreen(),
            '/stats': (_) => StatsScreen(),
          },
        );
      },
    );
  }
}
