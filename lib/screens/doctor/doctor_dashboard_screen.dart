// lib/screens/doctor/doctor_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/dummy_data.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/dashboard_section_title.dart';
import '../../widgets/dashboard/dashboard_metric_card.dart';
import '../../widgets/dashboard/dashboard_quick_action_card.dart';
import '../../widgets/dashboard/dashboard_banner_card.dart';
import '../../widgets/doctor/patient_list_card.dart';

class DoctorDashboardScreen extends ConsumerWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final patients = dummyPatients.where((p) => p.hasGrantedAccess).toList();
    final highRisk = patients.where((p) => p.riskLevel == 'High Risk').length;
    final moderateRisk = patients.where((p) => p.riskLevel == 'Moderate Risk').length;
    final name = auth.userName ?? 'Doctor';

    return Scaffold(
      backgroundColor: DoctorColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: DoctorColors.background,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: DashboardHeader(
                title: 'Hello, $name 👋',
                subtitle: 'Clinical Dashboard',
                gradient: DoctorColors.mainGradient,
                textColor: AppColors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.logout_rounded, color: AppColors.white, size: 20),
                ),
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go(AppRoutes.roleSelection);
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),

                // ── Insights Row (Metric Cards) ─────────────────
                Row(
                  children: [
                    Expanded(
                      child: DashboardMetricCard(
                        label: 'Total Patients',
                        value: '${patients.length}',
                        icon: Icons.people_rounded,
                        color: DoctorColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DashboardMetricCard(
                        label: 'High Risk',
                        value: '$highRisk',
                        icon: Icons.warning_amber_rounded,
                        color: DoctorColors.highRisk,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Quick Actions ─────────────────────────────
                const DashboardSectionTitle(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DashboardQuickActionCard(
                        icon: '👥',
                        label: 'All\nPatients',
                        color: DoctorColors.primary,
                        onTap: () => context.go(AppRoutes.patientList),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DashboardQuickActionCard(
                        icon: '🚨',
                        label: 'High Risk\nCases',
                        color: DoctorColors.highRisk,
                        onTap: () => context.go(AppRoutes.patientList),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DashboardQuickActionCard(
                        icon: '📊',
                        label: 'Detailed\nAnalytics',
                        color: DoctorColors.accent,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── MAIN CTA ─────────────────────────────────
                PrimaryButton(
                  label: '📋  Review Patient Reports',
                  gradient: DoctorColors.mainGradient,
                  height: 58,
                  onPressed: () => context.go(AppRoutes.patientList),
                ),
                const SizedBox(height: 24),

                // ── Risk Distribution Chart ──────────────────
                const DashboardSectionTitle(title: 'Patient Risk Distribution'),
                const SizedBox(height: 12),
                _buildRiskChart(highRisk, moderateRisk, patients.length - highRisk - moderateRisk),
                const SizedBox(height: 24),

                // ── Recent Patients Section ──────────────────
                DashboardSectionTitle(
                  title: 'Your Patients',
                  actionLabel: 'View All',
                  actionColor: DoctorColors.primary,
                  onActionPressed: () => context.go(AppRoutes.patientList),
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

                const SizedBox(height: 20),

                // ── Bottom Banner ────────────────────────────
                DashboardBannerCard(
                  emoji: '🏥',
                  title: 'Clinical Support',
                  subtitle: 'Immediate attention for high-risk patients',
                  gradient: const LinearGradient(
                    colors: [DoctorColors.highRisk, DoctorColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () {},
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskChart(int high, int moderate, int low) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DoctorColors.divider),
      ),
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              value: high.toDouble(),
              title: 'High',
              color: DoctorColors.highRisk,
              radius: 50,
              titleStyle: AppTextStyles.bodySmall(color: AppColors.white),
            ),
            PieChartSectionData(
              value: moderate.toDouble(),
              title: 'Med',
              color: DoctorColors.warning,
              radius: 50,
              titleStyle: AppTextStyles.bodySmall(color: AppColors.white),
            ),
            PieChartSectionData(
              value: low.toDouble() < 1 ? 1 : low.toDouble(),
              title: 'Low',
              color: DoctorColors.lowRisk,
              radius: 50,
              titleStyle: AppTextStyles.bodySmall(color: AppColors.white),
            ),
          ],
        ),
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
