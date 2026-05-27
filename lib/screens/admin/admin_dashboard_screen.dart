// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/dummy_data.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/common/status_badge.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  // local mutable copy so we can approve/reject in demo
  late List<_MutableRequest> _requests;

  @override
  void initState() {
    super.initState();
    _requests = dummyVerificationRequests
        .map((r) => _MutableRequest(
      id: r.id,
      name: r.name,
      email: r.email,
      specialization: r.specialization,
      licenseId: r.licenseId,
      hospitalName: r.hospitalName,
      status: r.status,
      appliedDate: r.appliedDate,
    ))
        .toList();
  }

  int get _pendingCount => _requests.where((r) => r.status == 'pending').length;
  int get _approvedCount => _requests.where((r) => r.status == 'approved').length;
  int get _rejectedCount => _requests.where((r) => r.status == 'rejected').length;

  void _updateStatus(String id, String newStatus) {
    setState(() {
      final req = _requests.firstWhere((r) => r.id == id);
      req.status = newStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: AdminColors.primary,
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
                decoration: const BoxDecoration(gradient: AdminColors.mainGradient),
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '🛡️  Admin Dashboard',
                      style: AppTextStyles.headingLarge(color: AppColors.white),
                    ),
                    Text(
                      auth.userEmail ?? 'admin@mindsense.ai',
                      style: AppTextStyles.bodySmall(color: AppColors.white.withOpacity(0.7)),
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
                  // ── Stats Row ─────────────────────────────────
                  Row(
                    children: [
                      Expanded(child: _StatTile(label: 'Pending', value: '$_pendingCount', color: AdminColors.pending)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatTile(label: 'Approved', value: '$_approvedCount', color: AdminColors.approved)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatTile(label: 'Rejected', value: '$_rejectedCount', color: AdminColors.rejected)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatTile(label: 'Patients', value: '${dummyPatients.length}', color: AdminColors.accent)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Doctor Verification Requests ──────────────
                  Text('Doctor Verification Requests', style: AppTextStyles.headingMedium()),
                  const SizedBox(height: 12),

                  ..._requests.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _VerificationCard(
                      request: r,
                      onApprove: r.status == 'pending'
                          ? () => _updateStatus(r.id, 'approved')
                          : null,
                      onReject: r.status == 'pending'
                          ? () => _updateStatus(r.id, 'rejected')
                          : null,
                    ),
                  )),

                  const SizedBox(height: 24),

                  // ── Registered Patients ────────────────────────
                  Text('Registered Patients', style: AppTextStyles.headingMedium()),
                  const SizedBox(height: 12),

                  ...dummyPatients.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PatientRow(patient: p),
                  )),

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

class _MutableRequest {
  final String id, name, email, specialization, licenseId;
  final String? hospitalName;
  String status;
  final DateTime appliedDate;

  _MutableRequest({
    required this.id,
    required this.name,
    required this.email,
    required this.specialization,
    required this.licenseId,
    this.hospitalName,
    required this.status,
    required this.appliedDate,
  });
}

class _StatTile extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.headingLarge(color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.bodySmall()),
        ],
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final _MutableRequest request;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _VerificationCard({
    required this.request,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final diff = DateTime.now().difference(request.appliedDate).inDays;
    final dateLabel = diff == 0 ? 'Today' : diff == 1 ? 'Yesterday' : '${diff}d ago';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.name,
                        style: AppTextStyles.headingSmall(color: AdminColors.textPrimary)),
                    Text(
                      request.email,
                      style: AppTextStyles.bodySmall(color: AdminColors.textSecondary),
                    ),
                  ],
                ),
              ),
              StatusBadge.verificationStatus(request.status),
            ],
          ),
          const SizedBox(height: 12),

          // Details chips
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Chip(Icons.medical_services_outlined, request.specialization),
              _Chip(Icons.badge_outlined, request.licenseId),
              if (request.hospitalName != null)
                _Chip(Icons.local_hospital_outlined, request.hospitalName!),
              _Chip(Icons.schedule_rounded, 'Applied $dateLabel'),
            ],
          ),

          // Approve / Reject buttons (only for pending)
          if (request.status == 'pending') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.close_rounded, size: 16, color: AdminColors.rejected),
                    label: Text('Reject',
                        style: AppTextStyles.labelMedium(color: AdminColors.rejected)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AdminColors.rejected),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text('Approve', style: AppTextStyles.labelMedium()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.approved,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onApprove,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AdminColors.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.bodySmall(color: AdminColors.textSecondary)),
        ],
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  final PatientModel patient;
  const _PatientRow({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        children: [
          Text(patient.name.substring(0, 1).toUpperCase(),
              style: AppTextStyles.headingMedium(color: AdminColors.accent)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.name,
                    style: AppTextStyles.bodyMedium(color: AdminColors.textPrimary)),
                Text(patient.email, style: AppTextStyles.bodySmall()),
              ],
            ),
          ),
          Text('${patient.sessions.length} sessions', style: AppTextStyles.bodySmall()),
        ],
      ),
    );
  }
}