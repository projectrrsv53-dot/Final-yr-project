import 'analysis_result.dart';

class PatientModel {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String email;
  final DateTime joinedDate;
  final List<AnalysisResult> sessions;
  final bool hasGrantedAccess;

  const PatientModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.email,
    required this.joinedDate,
    required this.sessions,
    this.hasGrantedAccess = false,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name'] ?? 'Unknown',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? 'Not specified',
      email: json['email'] ?? '',
      joinedDate: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      sessions: (json['sessions'] as List? ?? [])
          .map((s) => AnalysisResult.fromJson(s))
          .toList(),
      hasGrantedAccess: json['has_granted_access'] ?? true,
    );
  }

  String get riskLevel {
    if (sessions.isEmpty) return 'No Data';
    final latest = sessions.first;
    if (latest.depression.isDepressed && latest.depression.confidence > 0.75) return 'High Risk';
    if (latest.depression.isDepressed) return 'Moderate Risk';
    return 'Low Risk';
  }

  String get latestSentiment => sessions.isEmpty ? '--' : sessions.first.sentiment.label;
  String get lastSessionDisplay => sessions.isEmpty
      ? 'No sessions'
      : _formatDate(sessions.first.timestamp);

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }
}
