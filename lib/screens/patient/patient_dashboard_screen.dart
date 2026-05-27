
// lib/screens/patient/patient_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/status_badge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analysis_provider.dart';
import '../../models/dummy_data.dart';
import '../../router/app_router.dart';

class PatientDashboardScreen extends ConsumerWidget {
  const PatientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final sessions = ref.watch(sessionHistoryProvider);
    final isFirstTime = auth.isFirstTimeUser;
    final name = auth.userName ?? 'Friend';

    return Scaffold(
      backgroundColor: PatientColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: PatientColors.background,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(name, context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: PatientColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: PatientColors.primary.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.notifications_none_rounded, size: 22),
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Mood Check Card ─────────────────
                _buildMoodCard(),
                const SizedBox(height: 20),

                // ── Quick Action Cards ──────────────
                Text('Analyse Now', style: AppTextStyles.headingSmall()),
                const SizedBox(height: 12),
                _buildQuickActions(context),
                const SizedBox(height: 24),

                // ── START AI ANALYSIS CTA ───────────
                PrimaryButton(
                  label: '🧠  Start AI Analysis',

                  gradient: PatientColors.mainGradient,

                  height: 58,

                  onPressed: () => context.go(
                    '${AppRoutes.patientUpload}?type=fusion',
                  ),
                ),
                const SizedBox(height: 24),

                // ── Recent / History section ────────
                if (isFirstTime)
                  _buildFirstTimeHint()
                else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Emotional Trend', style: AppTextStyles.headingSmall()),
                      TextButton(
                        onPressed: () {},
                        child: Text('View All', style: AppTextStyles.bodySmall(color: PatientColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTrendChart(),
                  const SizedBox(height: 20),
                  Text('Recent Sessions', style: AppTextStyles.headingSmall()),
                  const SizedBox(height: 12),
                  ...sessions.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SessionCard(session: s),
                  )),
                ],

                const SizedBox(height: 20),
                // ── Connect with Doctor ─────────────
                _buildConnectDoctorBanner(context),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String name, BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: PatientColors.cardGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Hello, $name 👋',
            style: AppTextStyles.displayMedium(color: PatientColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text('How are you feeling today?', style: AppTextStyles.bodyMedium()),
        ],
      ),
    );
  }

  Widget _buildMoodCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PatientColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PatientColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Mood Check', style: AppTextStyles.headingSmall()),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['😢', '😕', '😐', '🙂', '😄'].map((emoji) {
              return GestureDetector(
                onTap: () {},
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: PatientColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: '🎙️',
            label: 'Upload\nAudio',
            color: PatientColors.primary,
            onTap: () => context.go(
              '${AppRoutes.patientUpload}?type=fusion',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: '📝',
            label: 'Upload\n Diary Entry',
            color: PatientColors.accent,
            onTap: () => context.go(
              '${AppRoutes.patientUpload}?type=text',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: '👨‍⚕️',
            label: 'Connect\nDoctor',
            color: const Color(0xFF9B59B6),
            onTap: () => context.go(AppRoutes.doctorConnect),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendChart() {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PatientColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PatientColors.divider),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => FlLine(
              color: PatientColors.divider,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  final i = v.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox();
                  return Text(days[i], style: AppTextStyles.bodySmall());
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: dummyMoodTrend.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), (e.value['score'] as double));
              }).toList(),
              isCurved: true,
              gradient: const LinearGradient(
                colors: [PatientColors.primary, PatientColors.accent],
              ),
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    PatientColors.primary.withOpacity(0.15),
                    PatientColors.accent.withOpacity(0.02),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              dotData: const FlDotData(show: false),
            ),
          ],
          minY: 0,
          maxY: 100,
        ),
      ),
    );
  }

  Widget _buildFirstTimeHint() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: PatientColors.cardGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PatientColors.divider),
      ),
      child: Column(
        children: [
          const Text('✨', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 12),
          Text('Your First Session', style: AppTextStyles.headingSmall()),
          const SizedBox(height: 8),
          Text(
            'Start by uploading an audio recording or transcript. Your emotional wellness journey begins here.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectDoctorBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.doctorConnect),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9B59B6), Color(0xFF7C6FCD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Text('👨‍⚕️', style: TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Connect With a Doctor',
                      style: AppTextStyles.headingSmall(color: AppColors.white)),
                  const SizedBox(height: 4),
                  Text('Share your reports securely',
                      style: AppTextStyles.bodySmall(color: AppColors.white.withOpacity(0.8))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: AppTextStyles.bodySmall(color: color)),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final AnalysisResult session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final dep = session.depression;
    final sent = session.sentiment;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PatientColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PatientColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _formatDate(session.timestamp),
                style: AppTextStyles.bodySmall(color: PatientColors.textHint),
              ),
              const Spacer(),
              StatusBadge(
                label: sent.isPositive ? '😊 Positive' : '😔 Negative',
                color: sent.isPositive ? PatientColors.success : PatientColors.error,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(dep.safeDisplayLabel, style: AppTextStyles.bodyMedium(color: PatientColors.textPrimary)),
          const SizedBox(height: 8),
          Row(
            children: [
              _InfoChip(label: 'Depression', value: dep.confidenceDisplay,
                  color: dep.isDepressed ? PatientColors.error : PatientColors.success),
              const SizedBox(width: 8),
              _InfoChip(label: 'Sentiment', value: sent.confidenceDisplay,
                  color: sent.isPositive ? PatientColors.success : PatientColors.warning),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: AppTextStyles.bodySmall(color: color).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
