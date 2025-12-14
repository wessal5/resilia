import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../task.dart';
import '../domain.dart';
import '../../utils/date_utils.dart';
import '../../core/app_colors.dart';

class AddTaskScreen extends StatefulWidget {
  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final StorageService storage = StorageService();
  final TextEditingController _title = TextEditingController();

  List<ActivityDomain> domains = [];
  String? selectedDomainId;
  int priority = 3;
  String date = dateToYMD(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await storage.init();
    domains = await storage.getDomains();
    if (domains.isNotEmpty) selectedDomainId = domains.first.id;
    setState(() {});
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty || selectedDomainId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task and select a domain')),
      );
      return;
    }

    final all = await storage.getAllTasks();
    all.add(
      HabitTask(
        title: _title.text.trim(),
        domainId: selectedDomainId!,
        priority: priority,
        date: date,
      ),
    );

    await storage.saveAllTasks(all);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (domains.isEmpty)
              Text(
                'Please add an Activity Domain first.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              )
            else
              DropdownButtonFormField<String>(
                value: selectedDomainId,
                items: domains
                    .map((d) =>
                        DropdownMenuItem(value: d.id, child: Text(d.name)))
                    .toList(),
                onChanged: (v) => setState(() => selectedDomainId = v),
                decoration:
                    const InputDecoration(labelText: 'Activity domain'),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Task name'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Priority', style: theme.textTheme.titleMedium),
                const SizedBox(width: 12),
                Expanded(
                  child: Slider(
                    value: priority.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '$priority',
                    activeColor: AppColors.primary,
                    onChanged: (v) =>
                        setState(() => priority = v.toInt()),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
