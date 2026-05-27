// lib/screens/patient/doctor_connect_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/common/custom_button.dart';
import '../../router/app_router.dart';

class DoctorConnectScreen extends StatefulWidget {
  const DoctorConnectScreen({super.key});

  @override
  State<DoctorConnectScreen> createState() => _DoctorConnectScreenState();
}

class _DoctorConnectScreenState extends State<DoctorConnectScreen> {
  String? _selectedDoctorId;
  bool _isConnecting = false;
  bool _connected = false;

  final List<_DoctorOption> _doctors = const [
    _DoctorOption(
      id: 'd1',
      name: 'Dr. Anjali Sharma',
      specialization: 'Psychiatrist',
      hospital: 'AIIMS Delhi',
      rating: 4.9,
      emoji: '👩‍⚕️',
    ),
    _DoctorOption(
      id: 'd2',
      name: 'Dr. Ravi Rao',
      specialization: 'Clinical Psychologist',
      hospital: 'Mind Care Clinic',
      rating: 4.7,
      emoji: '👨‍⚕️',
    ),
    _DoctorOption(
      id: 'd3',
      name: 'Dr. Meena Pillai',
      specialization: 'Neurologist',
      hospital: 'Apollo Hospital',
      rating: 4.8,
      emoji: '👩‍⚕️',
    ),
  ];

  Future<void> _handleConnect() async {
    if (_selectedDoctorId == null) return;
    setState(() => _isConnecting = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() { _isConnecting = false; _connected = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PatientColors.background,
      appBar: AppBar(
        backgroundColor: PatientColors.background,
        title: Text('Connect with Doctor', style: AppTextStyles.headingMedium()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go(AppRoutes.patientDashboard),
        ),
      ),
      body: _connected ? _buildSuccessView() : _buildConnectView(),
    );
  }

  Widget _buildConnectView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Info Banner ───────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9B59B6), Color(0xFF7C6FCD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Text('🛡️', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Secure Data Sharing',
                          style: AppTextStyles.headingSmall(color: AppColors.white)),
                      const SizedBox(height: 4),
                      Text(
                        'Only the doctor you select can view your analysis reports.',
                        style: AppTextStyles.bodySmall(color: AppColors.white.withOpacity(0.85)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Text('Choose Your Doctor',
              style: AppTextStyles.labelSmall(color: PatientColors.primary)),
          const SizedBox(height: 12),

          // ── Doctor list ──────────────────────────────
          ..._doctors.map((doc) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DoctorCard(
              doctor: doc,
              isSelected: _selectedDoctorId == doc.id,
              onTap: () => setState(() => _selectedDoctorId = doc.id),
            ),
          )),

          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Grant Access & Connect',
            gradient: _selectedDoctorId != null ? PatientColors.mainGradient : null,
            solidColor: _selectedDoctorId != null ? null : PatientColors.textHint,
            isLoading: _isConnecting,
            onPressed: _selectedDoctorId != null ? _handleConnect : null,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'You can revoke access at any time from Settings.',
              style: AppTextStyles.bodySmall(),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    final doctor = _doctors.firstWhere((d) => d.id == _selectedDoctorId);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 20),
            Text('Connected!', style: AppTextStyles.displayMedium()),
            const SizedBox(height: 12),
            Text(
              '${doctor.name} can now view your analysis reports securely.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge(),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Go to Dashboard',
              gradient: PatientColors.mainGradient,
              onPressed: () => context.go(AppRoutes.patientDashboard),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final _DoctorOption doctor;
  final bool isSelected;
  final VoidCallback onTap;

  const _DoctorCard({
    required this.doctor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? PatientColors.primarySurface : PatientColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? PatientColors.primary : PatientColors.divider,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: PatientColors.primary.withOpacity(0.1), blurRadius: 12)]
              : [],
        ),
        child: Row(
          children: [
            Text(doctor.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor.name,
                      style: AppTextStyles.headingSmall(color: PatientColors.textPrimary)),
                  const SizedBox(height: 3),
                  Text(
                    '${doctor.specialization} • ${doctor.hospital}',
                    style: AppTextStyles.bodySmall(),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB347), size: 14),
                      const SizedBox(width: 3),
                      Text('${doctor.rating}', style: AppTextStyles.bodySmall()),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: PatientColors.primary, size: 24),
          ],
        ),
      ),
    );
  }
}

class _DoctorOption {
  final String id, name, specialization, hospital, emoji;
  final double rating;
  const _DoctorOption({
    required this.id,
    required this.name,
    required this.specialization,
    required this.hospital,
    required this.rating,
    required this.emoji,
  });
}