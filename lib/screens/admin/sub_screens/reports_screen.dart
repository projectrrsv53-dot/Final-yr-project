import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../providers/admin_provider.dart';

class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminReportsProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text('System Reports'),
        backgroundColor: AdminColors.background,
        elevation: 0,
      ),
      body: reportsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (reports) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ReportCard(
                title: 'Total Users',
                value: reports['total_users']?.toString() ?? '0',
                icon: Icons.people,
              ),
              _ReportCard(
                title: 'Active Sessions',
                value: reports['active_sessions']?.toString() ?? '0',
                icon: Icons.assessment,
              ),
              _ReportCard(
                title: 'Average Wellness Score',
                value: '${reports['avg_score']?.toString() ?? '0'}%',
                icon: Icons.favorite,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _ReportCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: AdminColors.primary, size: 30),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyMedium()),
              Text(value, style: AppTextStyles.headingLarge(color: AdminColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}
