import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../providers/admin_provider.dart';
import '../../../models/patient_model.dart';

class AdminPatientsScreen extends ConsumerWidget {
  const AdminPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientsAsync = ref.watch(adminPatientsProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text('Manage Patients'),
        backgroundColor: AdminColors.background,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(adminPatientsProvider),
        child: patientsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
          data: (patients) {
            if (patients.isEmpty) {
              return const Center(child: Text('No patients found'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                return _PatientCard(patient: patient);
              },
            );
          },
        ),
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final PatientModel patient;
  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AdminColors.accent.withOpacity(0.1),
            child: Text(patient.name[0], style: AppTextStyles.labelMedium(color: AdminColors.accent)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.name, style: AppTextStyles.headingSmall()),
                Text(patient.email, style: AppTextStyles.bodySmall()),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${patient.sessions.length}', style: AppTextStyles.headingSmall()),
              Text('sessions', style: AppTextStyles.bodySmall()),
            ],
          ),
        ],
      ),
    );
  }
}
