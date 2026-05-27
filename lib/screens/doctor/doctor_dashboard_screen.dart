// lib/screens/doctor/doctor_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/dummy_data.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/doctor/stat_summary_card.dart';
import '../../widgets/doctor/patient_list_card.dart';

class DoctorDashboardScreen extends ConsumerWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final patients = dummyPatients.where((p) => p.hasGrantedAccess).toList();
    final highRisk = patients.where((p) => p.riskLevel == 'High Risk').length;
    final moderateRisk = patients.where((p) => p.riskLevel == 'Moderate Risk').length;

    return Scaffold(
      backgroundColor: DoctorColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 160,
            backgroundColor: DoctorColors.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: AppColors.white),
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go(AppRoutes.roleSelection);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: DoctorColors.mainGradient),
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Hello, ${auth.userName ?? 'Doctor'} 👋',
                      style: AppTextStyles.bodyMedium(color: AppColors.white.withOpacity(0.85)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Clinical Dashboard',
                      style: AppTextStyles.headingLarge(color: AppColors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Stats Row ────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: StatSummaryCard(
                          label: 'Total Patients',
                          value: '${patients.length}',
                          icon: Icons.people_rounded,
                          color: DoctorColors.primary,
                          subtitle: 'with access',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatSummaryCard(
                          label: 'High Risk',
                          value: '$highRisk',
                          icon: Icons.warning_amber_rounded,
                          color: DoctorColors.highRisk,
                          subtitle: 'need attention',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatSummaryCard(
                          label: 'Moderate',
                          value: '$moderateRisk',
                          icon: Icons.info_rounded,
                          color: DoctorColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── High risk alert ───────────────────────────
                  if (highRisk > 0) ...[
                    _HighRiskAlert(count: highRisk),
                    const SizedBox(height: 20),
                  ],

                  // ── Recent patients ────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Your Patients', style: AppTextStyles.headingMedium()),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.patientList),
                        child: Text(
                          'View All →',
                          style: AppTextStyles.bodySmall(color: DoctorColors.primary)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (patients.isEmpty)
                    _EmptyPatientsCard()
                  else
                    ...patients.take(3).map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PatientListCard(
                        patient: p,
                        onTap: () => context.go(
                          AppRoutes.patientAnalytics.replaceFirst(':patientId', p.id),
                        ),
                      ),
                    )),

                  const SizedBox(height: 24),

                  // ── View all patients ─────────────────────────
                  PrimaryButton(
                    label: '📋  View All Patients',
                    gradient: DoctorColors.mainGradient,
                    onPressed: () => context.go(AppRoutes.patientList),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HighRiskAlert extends StatelessWidget {
  final int count;
  const _HighRiskAlert({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DoctorColors.highRisk.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DoctorColors.highRisk.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('🚨', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count patient${count > 1 ? 's' : ''} at high risk',
                  style: AppTextStyles.headingSmall(color: DoctorColors.highRisk),
                ),
                Text(
                  'Immediate clinical attention may be required.',
                  style: AppTextStyles.bodySmall(color: DoctorColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPatientsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: DoctorColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DoctorColors.divider),
      ),
      child: Column(
        children: [
          const Text('👥', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text('No patients yet', style: AppTextStyles.headingSmall()),
          const SizedBox(height: 6),
          Text(
            'Patients who grant you access will appear here.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(),
          ),
        ],
      ),
    );
  }
}