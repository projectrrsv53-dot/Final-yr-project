// lib/screens/doctor/patient_analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/dummy_data.dart';
import '../../router/app_router.dart';
import '../../widgets/doctor/analytics_detail.dart';
import '../../widgets/common/status_badge.dart';

class PatientAnalyticsScreen extends StatelessWidget {
  final String patientId;

  const PatientAnalyticsScreen({super.key, required this.patientId});

  PatientModel? get _patient {
    try {
      return dummyPatients.firstWhere((p) => p.id == patientId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final patient = _patient;

    if (patient == null) {
      return Scaffold(
        backgroundColor: DoctorColors.background,
        appBar: AppBar(
          backgroundColor: DoctorColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => context.go(AppRoutes.patientList),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('❓', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text('Patient not found', style: AppTextStyles.headingMedium()),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DoctorColors.background,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar ────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: DoctorColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => context.go(AppRoutes.patientList),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: DoctorColors.mainGradient),
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        _InitialsAvatar(name: patient.name),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                patient.name,
                                style: AppTextStyles.headingLarge(color: AppColors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${patient.age} yrs • ${patient.gender} • ${patient.sessions.length} sessions',
                                style: AppTextStyles.bodySmall(
                                    color: AppColors.white.withOpacity(0.85)),
                              ),
                              const SizedBox(height: 6),
                              StatusBadge.risk(patient.riskLevel),
                            ],
                          ),
                        ),
                      ],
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
                  // ── Patient info card ─────────────────────────
                  _PatientInfoCard(patient: patient),
                  const SizedBox(height: 20),

                  // ── Analytics detail (chart + sessions) ──────
                  AnalyticsDetail(patient: patient),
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

class _InitialsAvatar extends StatelessWidget {
  final String name;
  const _InitialsAvatar({required this.name});

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withOpacity(0.2),
        border: Border.all(color: AppColors.white.withOpacity(0.4), width: 2),
      ),
      child: Center(
        child: Text(
          _initials,
          style: AppTextStyles.headingMedium(color: AppColors.white),
        ),
      ),
    );
  }
}

class _PatientInfoCard extends StatelessWidget {
  final PatientModel patient;
  const _PatientInfoCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DoctorColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DoctorColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patient Info', style: AppTextStyles.headingSmall()),
          const SizedBox(height: 14),
          _InfoRow(icon: Icons.email_outlined, label: 'Email', value: patient.email),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Member since',
            value: '${DateTime.now().difference(patient.joinedDate).inDays} days ago',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.bar_chart_rounded,
            label: 'Latest sentiment',
            value: patient.latestSentiment.isEmpty ? '--' : patient.latestSentiment,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.verified_user_outlined,
            label: 'Data access',
            value: patient.hasGrantedAccess ? 'Granted' : 'Not granted',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: DoctorColors.textHint),
        const SizedBox(width: 8),
        Text('$label: ', style: AppTextStyles.bodySmall()),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium(color: DoctorColors.textPrimary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}