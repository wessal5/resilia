import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../task.dart';
import '../domain.dart';
import '../../utils/date_utils.dart';
import '../../core/app_colors.dart';

class TodoScreen extends StatefulWidget {
  @override
  _TodoScreenState createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final StorageService storage = StorageService();
  List<HabitTask> tasks = [];
  List<ActivityDomain> domains = [];
  String today = dateToYMD(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await storage.init();
    final all = await storage.getAllTasks();
    tasks = all.where((t) => t.date == today).toList();
    domains = await storage.getDomains();
    _sortTasks();
    setState(() {});
  }

  void _sortTasks() {
    tasks.sort((a, b) {
      final cmp = b.priority.compareTo(a.priority);
      if (cmp != 0) return cmp;
      return a.title.compareTo(b.title);
    });
  }

  Future<void> _toggle(HabitTask t) async {
    final all = await storage.getAllTasks();
    final idx = all.indexWhere((x) => x.id == t.id);
    if (idx == -1) return;
    all[idx].completed = !all[idx].completed;
    await storage.saveAllTasks(all);
    await _load();
  }

  double dailyPercent() {
    if (tasks.isEmpty) return 0;
    final done = tasks.where((t) => t.completed).length;
    return (done / tasks.length) * 100;
  }

  Future<void> _openAddBottomSheet() async {
    if (domains.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one Activity Domain first.'),
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: AddTaskBottomSheet(domains: domains),
        );
      },
    );

    if (result == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Today : ',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: formatDisplay(DateTime.now()),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: tasks.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 40),
                  Center(
                    child: Text(
                      'No tasks for today. Add one using the button below.',
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: tasks.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Daily completion: ${dailyPercent().toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }

                  final t = tasks[index - 1];
                  final domainName = domains
                      .firstWhere(
                        (d) => d.id == t.domainId,
                        orElse: () => ActivityDomain(name: 'Unknown'),
                      )
                      .name;

                  return Card(
                    color: AppColors.surface,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Checkbox(
                        value: t.completed,
                        activeColor: AppColors.primary,
                        onChanged: (_) => _toggle(t),
                      ),
                      title: Text(
                        t.title,
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        '$domainName • Priority: ${'⭐' * t.priority}',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: AppColors.textSecondary,
                        onPressed: () async {
                          final all = await storage.getAllTasks();
                          all.removeWhere((x) => x.id == t.id);
                          await storage.saveAllTasks(all);
                          await _load();
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBottomSheet,
        label: const Text('Add Task'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class AddTaskBottomSheet extends StatefulWidget {
  final List<ActivityDomain> domains;
  AddTaskBottomSheet({required this.domains});

  @override
  _AddTaskBottomSheetState createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  final StorageService storage = StorageService();
  final TextEditingController _title = TextEditingController();
  String? selectedDomainId;
  int priority = 3;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.domains.isNotEmpty) {
      selectedDomainId = widget.domains.first.id;
    }
  }

  Widget _buildStars() {
    return Row(
      children: List.generate(5, (i) {
        final idx = i + 1;
        return IconButton(
          icon: Icon(idx <= priority ? Icons.star : Icons.star_border),
          color: idx <= priority ? AppColors.primary : AppColors.textSecondary,
          onPressed: () => setState(() => priority = idx),
        );
      }),
    );
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || selectedDomainId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task name and select a domain.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await storage.init();

    final all = await storage.getAllTasks();
    all.add(
      HabitTask(
        title: title,
        domainId: selectedDomainId!,
        priority: priority,
        date: dateToYMD(DateTime.now()),
      ),
    );

    await storage.saveAllTasks(all);
    setState(() => _saving = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.softGray,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add Task',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedDomainId,
              items: widget.domains
                  .map(
                    (d) => DropdownMenuItem(value: d.id, child: Text(d.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => selectedDomainId = v),
              decoration: const InputDecoration(labelText: 'Activity domain'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Task name'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Priority:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                _buildStars(),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
