import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../models/domain.dart';
import '../models/user_settings.dart';

class StorageService {
  static const _kUserKey = 'user_settings';
  static const _kDomainsKey = 'domains';
  static const _kTasksKey = 'tasks';
  static const _kReminderKey = 'reminder';
  static const _kInstallDate = 'install_date';

  static SharedPreferences? _prefs;
  static bool _initialized = false;

  /// MUST be called once before using StorageService
  Future<void> init() async {
    if (_initialized) return;

    _prefs = await SharedPreferences.getInstance();

    if (!_prefs!.containsKey(_kInstallDate)) {
      await _prefs!.setString(_kInstallDate, DateTime.now().toIso8601String());
    }

    _initialized = true;
  }

  /// Safe getter (prevents silent crashes)
  SharedPreferences get _safePrefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() in main().');
    }
    return _prefs!;
  }

  // ---------------- USER ----------------

  bool hasSeenOnboarding() {
    return _safePrefs.getString(_kUserKey) != null;
  }

  Future<void> saveUserSettings(UserSettings user) async {
    await _safePrefs.setString(_kUserKey, jsonEncode(user.toJson()));
  }

  UserSettings? getUserSettings() {
    final s = _safePrefs.getString(_kUserKey);
    if (s == null) return null;
    return UserSettings.fromJson(jsonDecode(s));
  }

  // ---------------- DOMAINS ----------------

  Future<List<ActivityDomain>> getDomains() async {
    final raw = _safePrefs.getString(_kDomainsKey);
    if (raw == null) return [];

    final list = jsonDecode(raw) as List;
    return list.map((e) => ActivityDomain.fromJson(e)).toList();
  }

  Future<void> saveDomains(List<ActivityDomain> domains) async {
    await _safePrefs.setString(
      _kDomainsKey,
      jsonEncode(domains.map((d) => d.toJson()).toList()),
    );
  }

  // ---------------- TASKS ----------------

  Future<List<HabitTask>> getAllTasks() async {
    final raw = _safePrefs.getString(_kTasksKey);
    if (raw == null) return [];

    final list = jsonDecode(raw) as List;
    return list.map((e) => HabitTask.fromJson(e)).toList();
  }

  Future<void> saveAllTasks(List<HabitTask> tasks) async {
    await _safePrefs.setString(
      _kTasksKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  // ---------------- REMINDER ----------------

  String? getReminder() => _safePrefs.getString(_kReminderKey);

  Future<void> setReminder(String text) async {
    await _safePrefs.setString(_kReminderKey, text);
  }

  // ---------------- INSTALL DATE ----------------

  DateTime getInstallDate() {
    final s = _safePrefs.getString(_kInstallDate)!;
    return DateTime.parse(s);
  }
}
