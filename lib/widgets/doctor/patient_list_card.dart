// lib/widgets/doctor/patient_list_card.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/dummy_data.dart';
import '../common/status_badge.dart';

class PatientListCard extends StatelessWidget {
  final PatientModel patient;
  final VoidCallback onTap;

  const PatientListCard({
    super.key,
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DoctorColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DoctorColors.divider),
            boxShadow: [
              BoxShadow(
                color: DoctorColors.primary.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Avatar
              _PatientAvatar(name: patient.name, riskLevel: patient.riskLevel),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            patient.name,
                            style: AppTextStyles.headingSmall(color: DoctorColors.textPrimary),
                          ),
                        ),
                        StatusBadge.risk(patient.riskLevel),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${patient.age} • ${patient.gender} • ${patient.sessions.length} sessions',
                      style: AppTextStyles.bodySmall(color: DoctorColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 12, color: DoctorColors.textHint),
                        const SizedBox(width: 4),
                        Text(
                          'Last: ${patient.lastSessionDisplay}',
                          style: AppTextStyles.bodySmall(color: DoctorColors.textHint),
                        ),
                        const Spacer(),
                        if (patient.hasGrantedAccess)
                          Row(
                            children: [
                              Icon(Icons.verified_rounded,
                                  size: 12, color: DoctorColors.success),
                              const SizedBox(width: 3),
                              Text(
                                'Access granted',
                                style: AppTextStyles.bodySmall(color: DoctorColors.success),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded,
                  color: DoctorColors.textHint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatientAvatar extends StatelessWidget {
  final String name;
  final String riskLevel;

  const _PatientAvatar({required this.name, required this.riskLevel});

  Color get _ringColor {
    switch (riskLevel) {
      case 'High Risk':
        return DoctorColors.highRisk;
      case 'Moderate Risk':
        return DoctorColors.warning;
      default:
        return DoctorColors.lowRisk;
    }
  }

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _ringColor, width: 2.5),
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DoctorColors.primarySurface,
          ),
          child: Center(
            child: Text(
              _initials,
              style: AppTextStyles.labelMedium(color: DoctorColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}