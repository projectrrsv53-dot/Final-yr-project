// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/dashboard_section_title.dart';
import '../../widgets/dashboard/dashboard_metric_card.dart';
import '../../widgets/dashboard/dashboard_quick_action_card.dart';
import '../../widgets/dashboard/dashboard_banner_card.dart';
import '../../models/doctor_verification_request.dart';
import '../../models/patient_model.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final requestsAsync = ref.watch(pendingDoctorsProvider);
    final patientsAsync = ref.watch(adminPatientsProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final verificationStatsAsync = ref.watch(verificationStatsProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          // ref.read(pendingDoctorsProvider.notifier).loadPendingDoctors();
          // ref.refresh(adminPatientsProvider);
          await ref
              .read(pendingDoctorsProvider.notifier)
              .loadPendingDoctors();

          ref.refresh(adminPatientsProvider);
          ref.refresh(dashboardStatsProvider);
          ref.refresh(verificationStatsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── AppBar ────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              backgroundColor: AdminColors.background,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: DashboardHeader(
                  title: 'Admin Dashboard 🛡️',
                  subtitle: auth.userEmail ?? 'admin@mindsense.ai',
                  gradient: AdminColors.mainGradient,
                  textColor: AppColors.white,
                ),
              ),
              actions: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.2),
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

                  // ── System Overview (Metric Cards) ──────────────
                  // _buildMetricRow(requestsAsync, patientsAsync),
                  _buildMetricRow(statsAsync),
                  const SizedBox(height: 24),

                  // ── Quick Actions ─────────────────────────────
                  const DashboardSectionTitle(title: 'Quick Actions'),
                  const SizedBox(height: 12),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),

                  // ── PRIMARY CTA ──────────────────────────────
                  PrimaryButton(
                    label: '🛡️  Review Pending Verifications',
                    gradient: AdminColors.mainGradient,
                    height: 58,
                    onPressed: () => context.push(AppRoutes.adminVerifications),
                  ),
                  const SizedBox(height: 24),

                  // ── Verification Activity (Chart) ─────────────
                  const DashboardSectionTitle(title: 'Verification Activity'),
                  const SizedBox(height: 12),
                  _buildVerificationChart (verificationStatsAsync),
                  const SizedBox(height: 24),

                  // ── Doctor Verification Requests ──────────────
                  const DashboardSectionTitle(title: 'Pending Requests'),
                  const SizedBox(height: 12),
                  _buildPendingRequestsList(context, ref, requestsAsync),
                  const SizedBox(height: 24),

                  // ── Registered Patients ────────────────────────
                  DashboardSectionTitle(
                    title: 'Recently Registered Patients',
                    actionLabel: 'View All',
                    actionColor: AdminColors.accent,
                    onActionPressed: () => context.push(AppRoutes.adminPatients),
                  ),
                  const SizedBox(height: 12),
                  _buildPatientsList(patientsAsync),
                  const SizedBox(height: 20),

                  // ── Bottom Banner ────────────────────────────
                  DashboardBannerCard(
                    emoji: '⚙️',
                    title: 'System Settings',
                    subtitle: 'Manage platform-wide configurations',
                    gradient: const LinearGradient(
                      colors: [AdminColors.primary, AdminColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    onTap: () => context.push(AppRoutes.adminSettings),
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildMetricRow(
  //   AsyncValue<List<DoctorVerificationRequest>> requestsAsync,
  //   AsyncValue<List<PatientModel>> patientsAsync,
  // ) {
  //   return requestsAsync.when(
  //     loading: () => const Center(child: CircularProgressIndicator()),
  //     error: (_, __) => const Text('Error loading metrics'),
  //     data: (requests) {
  //       final pending = requests.where((r) => r.status == 'pending').length;
  //       final approved = requests.where((r) => r.status == 'approved').length;
  //       final patients = patientsAsync.value?.length ?? 0;
  //
  //       return Row(
  //         children: [
  //           Expanded(
  //             child: DashboardMetricCard(
  //               label: 'Pending',
  //               value: '$pending',
  //               color: AdminColors.pending,
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: DashboardMetricCard(
  //               label: 'Approved',
  //               value: '$approved',
  //               color: AdminColors.approved,
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: DashboardMetricCard(
  //               label: 'Patients',
  //               value: '$patients',
  //               color: AdminColors.accent,
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  Widget _buildMetricRow(
      AsyncValue<Map<String, dynamic>> statsAsync,
      ) {
    return statsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      error: (_, __) => const Text(
        'Error loading metrics',
      ),

      data: (stats) {
        return Row(
          children: [
            Expanded(
              child: DashboardMetricCard(
                label: 'Pending',
                value: '${stats['pending_doctors']}',
                color: AdminColors.pending,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: DashboardMetricCard(
                label: 'Approved',
                value: '${stats['approved_doctors']}',
                color: AdminColors.approved,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: DashboardMetricCard(
                label: 'Patients',
                value: '${stats['patients']}',
                color: AdminColors.accent,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DashboardQuickActionCard(
            icon: '👨‍⚕️',
            label: 'Verify\nDoctors',
            color: AdminColors.accent,
            onTap: () => context.push(AppRoutes.adminVerifications),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DashboardQuickActionCard(
            icon: '👥',
            label: 'Manage\nPatients',
            color: AdminColors.primary,
            onTap: () => context.push(AppRoutes.adminPatients),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DashboardQuickActionCard(
            icon: '📄',
            label: 'System\nReports',
            color: AdminColors.primaryLight,
            onTap: () => context.push(AppRoutes.adminReports),
          ),
        ),
      ],
    );
  }

  // Widget _buildVerificationChart(AsyncValue<List<DoctorVerificationRequest>> requestsAsync) {
  //   return Container(
  //     height: 180,
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: AppColors.white,
  //       borderRadius: BorderRadius.circular(18),
  //       border: Border.all(color: AdminColors.divider),
  //     ),
  //     child: requestsAsync.when(
  //       loading: () => const Center(child: CircularProgressIndicator()),
  //       error: (_, __) => const Center(child: Text('Chart error')),
  //       data: (requests) {
  //         final pending = requests.where((r) => r.status == 'pending').length.toDouble();
  //         final approved = requests.where((r) => r.status == 'approved').length.toDouble();
  //         final rejected = requests.where((r) => r.status == 'rejected').length.toDouble();
  //
  //         return BarChart(
  //           BarChartData(
  //             titlesData: const FlTitlesData(show: false),
  //             borderData: FlBorderData(show: false),
  //             gridData: const FlGridData(show: false),
  //             barGroups: [
  //               BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: approved, color: AdminColors.approved, width: 16)]),
  //               BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: pending, color: AdminColors.pending, width: 16)]),
  //               BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: rejected, color: AdminColors.rejected, width: 16)]),
  //             ],
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }
  Widget _buildVerificationChart(
      AsyncValue<Map<String, dynamic>> statsAsync,
      ) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AdminColors.divider,
        ),
      ),
      child: statsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (_, __) => const Center(
          child: Text('Chart error'),
        ),

        data: (stats) {
          final approved =
          (stats['approved'] ?? 0).toDouble();

          final pending =
          (stats['pending'] ?? 0).toDouble();

          final rejected =
          (stats['rejected'] ?? 0).toDouble();

          final maxValue = [
            approved,
            pending,
            rejected,
            5.0
          ].reduce((a, b) => a > b ? a : b);

          return Column(
            children: [
              Expanded(
                child: BarChart(
                  BarChartData(
                    maxY: maxValue + 2,

                    borderData:
                    FlBorderData(show: false),

                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),

                    titlesData: FlTitlesData(
                      topTitles:
                      const AxisTitles(),
                      rightTitles:
                      const AxisTitles(),

                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                        ),
                      ),

                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget:
                              (value, meta) {
                            switch (value.toInt()) {
                              case 0:
                                return const Padding(
                                  padding:
                                  EdgeInsets.only(
                                      top: 8),
                                  child:
                                  Text('Approved'),
                                );

                              case 1:
                                return const Padding(
                                  padding:
                                  EdgeInsets.only(
                                      top: 8),
                                  child:
                                  Text('Pending'),
                                );

                              case 2:
                                return const Padding(
                                  padding:
                                  EdgeInsets.only(
                                      top: 8),
                                  child:
                                  Text('Rejected'),
                                );
                            }

                            return const SizedBox();
                          },
                        ),
                      ),
                    ),

                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY: approved,
                            color:
                            AdminColors.approved,
                            width: 30,
                            borderRadius:
                            BorderRadius.circular(
                                8),
                          ),
                        ],
                      ),

                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY: pending,
                            color:
                            AdminColors.pending,
                            width: 30,
                            borderRadius:
                            BorderRadius.circular(
                                8),
                          ),
                        ],
                      ),

                      BarChartGroupData(
                        x: 2,
                        barRods: [
                          BarChartRodData(
                            toY: rejected,
                            color:
                            AdminColors.rejected,
                            width: 30,
                            borderRadius:
                            BorderRadius.circular(
                                8),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [
                  _legend(
                    AdminColors.approved,
                    'Approved',
                  ),
                  _legend(
                    AdminColors.pending,
                    'Pending',
                  ),
                  _legend(
                    AdminColors.rejected,
                    'Rejected',
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
  Widget _legend(
      Color color,
      String label,
      ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius:
            BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }

  Widget _buildPendingRequestsList(BuildContext context, WidgetRef ref, AsyncValue<List<DoctorVerificationRequest>> requestsAsync) {
    return requestsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, __) => Center(child: Text('Error: $e')),
      data: (requests) {
        final pending = requests.where((r) => r.status == 'pending').toList();
        if (pending.isEmpty) {
          return _buildEmptyCard('No pending doctor requests');
        }
        return Column(
          children: pending.take(3).map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _VerificationCard(
              request: r,
              onApprove: () => _updateDoctorStatus(context, ref, r.id, 'approved'),
              onReject: () => _updateDoctorStatus(context, ref, r.id, 'rejected'),
            ),
          )).toList(),
        );
      },
    );
  }

  Future<void> _updateDoctorStatus(BuildContext context, WidgetRef ref, String id, String status) async {
    final success = await ref.read(pendingDoctorsProvider.notifier).updateStatus(id, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Update successful' : 'Failed to update status')),
      );
    }
  }

  Widget _buildPatientsList(AsyncValue<List<PatientModel>> patientsAsync) {
    return patientsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, __) => Center(child: Text('Error: $e')),
      data: (patients) {
        if (patients.isEmpty) {
          return _buildEmptyCard('No registered patients found');
        }
        return Column(
          children: patients.take(5).map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PatientCard(patient: p),
          )).toList(),
        );
      },
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Center(
        child: Text(message, style: AppTextStyles.bodyMedium()),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final DoctorVerificationRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _VerificationCard({
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminColors.divider),
            boxShadow: [
              BoxShadow(
                color: AdminColors.primary.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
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
                      onPressed: onReject,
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
                      onPressed: onApprove,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AdminColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                patient.name.substring(0, 1).toUpperCase(),
                style: AppTextStyles.headingSmall(color: AdminColors.accent),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.name, style: AppTextStyles.bodyMedium(color: AdminColors.textPrimary)),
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
