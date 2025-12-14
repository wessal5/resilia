import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          /// Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resilia',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Build consistency daily',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          /// Navigation items
          _DrawerItem(
            icon: Icons.category_outlined,
            label: 'Activity Domains',
            route: '/domains',
          ),
          _DrawerItem(
            icon: Icons.checklist_rounded,
            label: 'Today’s Tasks',
            route: '/todo',
          ),
          _DrawerItem(
            icon: Icons.alarm_outlined,
            label: 'Reminder',
            route: '/add_reminder',
          ),
          _DrawerItem(
            icon: Icons.bar_chart_rounded,
            label: 'Statistics',
            route: '/stats',
          ),

          const Spacer(),

          Divider(color: AppColors.border),

          _DrawerItem(
            icon: Icons.people_outline,
            label: 'Friends (coming soon)',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feature coming soon')),
              );
            },
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? route;
  final VoidCallback? onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    this.route,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge,
      ),
      onTap: onTap ??
          () {
            Navigator.pop(context);
            if (route != null) {
              Navigator.pushNamed(context, route!);
            }
          },
    );
  }
}
