import 'package:flutter/material.dart';

import '../../services/storage_service.dart';
import '../../widgets/typing_text.dart';
import '../../widgets/percentage_circle.dart';
import '../domain.dart';
import '../task.dart';
import '../../core/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService storage = StorageService();

  String greeting = '';
  bool isFirstLaunch = false;

  String? reminder;
  double overallPercent = 0;
  List<ActivityDomain> domains = [];

  @override
  void initState() {
    super.initState();
    _initGreeting();
    _loadAll();
  }

  // ---------------- GREETING ----------------
  Future<void> _initGreeting() async {
    final settings = storage.getUserSettings();

    if (settings == null) {
      greeting = 'Welcome to Resilia';
      isFirstLaunch = true;
    } else {
      final name = settings.name;
      greeting = 'Welcome back, $name';
      isFirstLaunch = false;
    }

    if (mounted) setState(() {});
  }

  // ---------------- DATA ----------------
  Future<void> _loadAll() async {
    reminder = storage.getReminder();
    domains = await storage.getDomains();
    await _calculateOverall();
    if (mounted) setState(() {});
  }

  Future<void> _calculateOverall() async {
    final tasks = await storage.getAllTasks();
    if (tasks.isEmpty) {
      overallPercent = 0;
      return;
    }

    final Map<String, List<HabitTask>> byDate = {};
    for (var t in tasks) {
      byDate.putIfAbsent(t.date, () => []).add(t);
    }

    double sum = 0;
    byDate.forEach((_, list) {
      final done = list.where((t) => t.completed).length;
      sum += list.isEmpty ? 0 : (done / list.length) * 100;
    });

    overallPercent = sum / byDate.length;
  }

  Future<double> domainPercent(String domainId) async {
    final tasks = await storage.getAllTasks();
    final domainTasks = tasks.where((t) => t.domainId == domainId).toList();

    if (domainTasks.isEmpty) return 0;
    final done = domainTasks.where((t) => t.completed).length;
    return (done / domainTasks.length) * 100;
  }

  Future<void> _openAndRefresh(String route) async {
    Navigator.pop(context);
    await Navigator.pushNamed(context, route);
    await _loadAll();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive font sizes
    final double titleFontSize = screenWidth >= 1200
        ? 32
        : screenWidth >= 900
        ? 28
        : screenWidth >= 600
        ? 24
        : 20;

    final double greetingFontSize = screenWidth >= 1200
        ? 28
        : screenWidth >= 900
        ? 24
        : screenWidth >= 600
        ? 20
        : 16;

    final int gridCount = screenWidth >= 900 ? 3 : 2;

    final double baseDomainSize = screenWidth >= 1200
        ? 160
        : screenWidth >= 900
        ? 140
        : screenWidth >= 700
        ? 120
        : screenWidth >= 600
        ? 105
        : 90;

    final double overallCircleSize = baseDomainSize * 2.1;

    final double domainTextSize = screenWidth >= 1200
        ? 20
        : screenWidth >= 900
        ? 18
        : screenWidth >= 600
        ? 16
        : 14;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 4,
        centerTitle: true,
        title: Text(
          'Resilia',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2.0,
            shadows: const [
              Shadow(
                color: Colors.black26,
                offset: Offset(2, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              padding: EdgeInsets.zero,
              decoration: const BoxDecoration(),
              child: Image.asset(
                'lib/assets/images/menu_background.jpg',
                fit: BoxFit.cover,
              ),
            ),
            _drawerItem(Icons.category, 'Activity Domains', '/domains'),
            _drawerItem(Icons.list, 'To-Do List', '/todo'),
            _drawerItem(Icons.alarm, 'Add Reminder', '/add_reminder'),
            _drawerItem(Icons.show_chart, 'Stats', '/stats'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TypingText(
                text: greeting,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: greetingFontSize,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (reminder != null && reminder!.trim().isNotEmpty) ...[
                TypingText(
                  text: 'Remember • $reminder',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: PercentageCircle(
                    percent: overallPercent,
                    size: overallCircleSize,
                    label: 'Overall progress',
                    progressColor: AppColors.primary,
                  ),
                ),
              ),
              if (domains.isEmpty)
                Text(
                  'No domains yet. Add some from the.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (domains.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 40,
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: domains.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCount,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 25,
                      childAspectRatio: screenWidth / (gridCount * 320),
                    ),
                    itemBuilder: (context, index) {
                      final d = domains[index];
                      return FutureBuilder<double>(
                        future: domainPercent(d.id),
                        builder: (context, snap) {
                          final p = snap.data ?? 0;
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    d.name,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: domainTextSize,
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                  PercentageCircle(
                                    percent: p,
                                    size: baseDomainSize,
                                    progressColor: AppColors.domainProgress,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      onTap: () => _openAndRefresh(route),
    );
  }
}
