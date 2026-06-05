import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../providers/admin_provider.dart';
import '../../../widgets/common/status_badge.dart';

class VerificationRequestsScreen extends ConsumerWidget {
  const VerificationRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(pendingDoctorsProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text('Verification Requests'),
        backgroundColor: AdminColors.background,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(pendingDoctorsProvider.notifier).loadPendingDoctors(),
        child: requestsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
          data: (requests) {
            if (requests.isEmpty) {
              return const Center(child: Text('No pending requests'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];
                return _RequestCard(request: request);
              },
            );
          },
        ),
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  final dynamic request;
  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AdminColors.primarySurface,
                child: Text(request.name[0], style: AppTextStyles.labelMedium(color: AdminColors.primary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.name, style: AppTextStyles.headingSmall()),
                    Text(request.specialization, style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
              StatusBadge.verificationStatus(request.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final success = await ref.read(pendingDoctorsProvider.notifier).updateStatus(request.id, 'rejected');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(success ? 'Request rejected' : 'Failed to update request')),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.rejected,
                    side: const BorderSide(color: AdminColors.rejected),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await ref.read(pendingDoctorsProvider.notifier).updateStatus(request.id, 'approved');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(success ? 'Request approved' : 'Failed to update request')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.approved,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
