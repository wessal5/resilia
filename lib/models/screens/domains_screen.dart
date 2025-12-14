import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../domain.dart';
//import '../task.dart';
import '../../core/app_colors.dart';

class DomainsScreen extends StatefulWidget {
  @override
  State<DomainsScreen> createState() => _DomainsScreenState();
}

class _DomainsScreenState extends State<DomainsScreen> {
  final StorageService storage = StorageService();
  final TextEditingController _ctrl = TextEditingController();
  List<ActivityDomain> domains = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await storage.init();
    domains = await storage.getDomains();
    if (mounted) setState(() {});
  }

  Future<void> _add() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;

    domains.add(ActivityDomain(name: name));
    await storage.saveDomains(domains);
    _ctrl.clear();
    setState(() {});
  }

  Future<void> _confirmAndRemove(ActivityDomain d) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            'Delete domain?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          content: Text(
            'All tasks under "${d.name}" will be permanently deleted.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final allTasks = await storage.getAllTasks();
    final remaining = allTasks.where((t) => t.domainId != d.id).toList();
    await storage.saveAllTasks(remaining);

    domains.removeWhere((x) => x.id == d.id);
    await storage.saveDomains(domains);

    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Domain deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(title: const Text('Activity Domains')),

        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              /// Add domain input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'New domain name',
                        hoverColor: AppColors.softGray,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(onPressed: _add, child: const Text('Add')),
                ],
              ),

              const SizedBox(height: 24),

              /// Domains list
              Expanded(
                child: domains.isEmpty
                    ? Center(
                        child: Text(
                          'No domains yet',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: domains.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final d = domains[i];
                          return Card(
                            child: ListTile(
                              title: Text(
                                d.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: AppColors.danger,
                                onPressed: () => _confirmAndRemove(d),
                              ),
                            ),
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
}
