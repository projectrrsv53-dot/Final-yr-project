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

                  // // ── Analytics detail (chart + sessions) ──────
                  // AnalyticsDetail(patient: patient),
                  // const SizedBox(height: 32),
                  AnalyticsDetail(sessions: patient.sessions,),
                  const SizedBox(height: 32),

                  Text(
                    'Session Notes',
                    style: AppTextStyles.headingSmall(),
                  ),

                  const SizedBox(height: 16),

                  // ...patient.sessions.map(
                  //
                  //       (session) => Padding(
                  //
                  //     padding: const EdgeInsets.only(bottom: 16),
                  //
                  //     child: _SessionDoctorNoteCard(
                  //       // patient: patient,
                  //       session: session,
                  //       sessionIndex:
                  //       patient.sessions.indexOf(session),
                  //     ),
                  //   ),
                  // ),
                  ...patient.sessions.asMap().entries.map(

                        (entry) {

                      final index = entry.key;

                      final session = entry.value;

                      return Padding(

                        padding: const EdgeInsets.only(bottom: 16),

                        child: _SessionDoctorNoteCard(

                          session: session,

                          sessionIndex: index,
                        ),
                      );
                    },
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

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {

    return Row(

      children: [

        Icon(
          icon,
          size: 16,
          color: DoctorColors.textHint,
        ),

        const SizedBox(width: 8),

        Text(
          '$label: ',
          style: AppTextStyles.bodySmall(),
        ),

        Expanded(

          child: Text(

            value,

            style: AppTextStyles.bodyMedium(
              color: DoctorColors.textPrimary,
            ),

            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
class _SessionDoctorNoteCard extends StatefulWidget {

  final dynamic session;

  final int sessionIndex;

  const _SessionDoctorNoteCard({

    required this.session,

    required this.sessionIndex,

    super.key,
  });

  @override
  State<_SessionDoctorNoteCard> createState() =>
      _SessionDoctorNoteCardState();
}

class _SessionDoctorNoteCardState
    extends State<_SessionDoctorNoteCard> {

  late TextEditingController _noteController;

  bool _isEditing = false;

  @override
  void initState() {

    super.initState();

    _noteController = TextEditingController(
      text: _generateDummyNote(),
    );
  }

  // String _generateDummyNote() {
  //
  //   final score =
  //       // widget.session.sentimentScore ?? 0;
  //   widget.session.score ?? 0;
  //
  //   if (score >= 80) {
  //
  //     return
  //       "Patient showing severe emotional distress indicators. Immediate monitoring and structured therapy sessions recommended.";
  //   }
  //
  //   if (score >= 60) {
  //
  //     return
  //       "Patient demonstrates moderate anxiety patterns. Suggested mindfulness tracking and CBT exercises.";
  //   }
  //
  //   if (score >= 40) {
  //
  //     return
  //       "Emotional condition appears stable with mild stress indicators. Continue regular follow-up sessions.";
  //   }
  //
  //   return
  //     "Patient emotional trends currently stable. Encourage positive routine maintenance.";
  // }
  String _generateDummyNote() {

    return
      "Patient demonstrates moderate emotional fluctuation patterns. Continue mindfulness activities and regular monitoring.";
  }
  @override
  void dispose() {

    _noteController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final session = widget.session;

    // final date = session.date ?? DateTime.now();
    // session.createdAt ?? DateTime.now();
    final String dummyDate = "17 Jul 2025";

    return Container(

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: DoctorColors.surface,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: DoctorColors.divider,
        ),
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          // ===================================================
          // HEADER
          // ===================================================

          Row(

            children: [

              Container(

                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(

                  color: DoctorColors.primary
                      .withOpacity(0.12),

                  borderRadius:
                  BorderRadius.circular(30),
                ),

                child: Text(

                  "SESSION ${widget.sessionIndex + 1}",

                  style:
                  AppTextStyles.bodySmall(
                    color: DoctorColors.primary,
                  ).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const Spacer(),

              Text(

                // "${date.day}/${date.month}/${date.year}",
              dummyDate,
                style:
                AppTextStyles.bodySmall(
                  color:
                  DoctorColors.textHint,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ===================================================
          // TITLE ROW
          // ===================================================

          Row(

            children: [

              Icon(
                Icons.edit_note_rounded,
                color: DoctorColors.primary,
                size: 20,
              ),

              const SizedBox(width: 8),

              Text(

                "Doctor Notes",

                style:
                AppTextStyles.bodyMedium(
                  color:
                  DoctorColors.textPrimary,
                ).copyWith(
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const Spacer(),

              IconButton(

                onPressed: () {

                  setState(() {

                    _isEditing = !_isEditing;
                  });
                },

                icon: Icon(

                  _isEditing
                      ? Icons.save_rounded
                      : Icons.edit_rounded,

                  color: DoctorColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ===================================================
          // NOTE BOX
          // ===================================================

          Container(

            width: double.infinity,

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(

              color: DoctorColors.background,

              borderRadius:
              BorderRadius.circular(14),

              border: Border.all(
                color: DoctorColors.divider,
              ),
            ),

            child: _isEditing

                ? TextField(

              controller: _noteController,

              maxLines: 6,

              decoration:
              const InputDecoration(

                border: InputBorder.none,

                hintText:
                "Write clinical notes...",
              ),

              style:
              AppTextStyles.bodyMedium(
                color:
                DoctorColors.textPrimary,
              ),
            )

                : Text(

              _noteController.text,

              style:
              AppTextStyles.bodyMedium(
                color:
                DoctorColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}