import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../core/app_colors.dart';

class AddReminderScreen extends StatefulWidget {
  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final StorageService storage = StorageService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await storage.init();
    _ctrl.text = storage.getReminder() ?? '';
    setState(() {});
  }

  Future<void> _save() async {
    await storage.setReminder(_ctrl.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Reminder')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Reminder message'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
