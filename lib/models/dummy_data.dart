// lib/models/dummy_data.dart
import '../services/api_service.dart'; // ← ADD THIS LINE at the top
// ─────────────────────────────────────────
//  ANALYSIS RESULT MODEL
//  (will later be replaced by API JSON response)
// ─────────────────────────────────────────
class AnalysisResult {
  final String sessionId;
  final DateTime timestamp;
  final DepressionResult depression;
  final SentimentResult sentiment;
  final double overallEmotionalScore;
  final String audioFileName;
  final String transcriptPreview;

  const AnalysisResult({
    required this.sessionId,
    required this.timestamp,
    required this.depression,
    required this.sentiment,
    required this.overallEmotionalScore,
    required this.audioFileName,
    required this.transcriptPreview,
  });
  // ══════════════════════════════════════════════════════════════════
  //  ADD THIS FACTORY — converts /predict-fusion response → UI model
  // ══════════════════════════════════════════════════════════════════
  factory AnalysisResult.fromFusionApi({
    required FusionApiResponse apiResponse,
    required String audioFileName,
  }) {
    final pred = apiResponse.fusionPrediction;

    // Depression result — direct from fusion model
    final depression = DepressionResult(
      label: pred.isDepressed ? 'depressed' : 'not depressed',
      confidence: pred.confidence,
    );

    // Sentiment — derived from fusion result as a proxy
    // Non-depressed + confidence ≥ 55% → Positive, otherwise Negative

    final sentiment = SentimentResult(
      label: apiResponse.sentimentLabel,
      confidence:
      apiResponse.sentimentConfidence,
    );

    // Overall wellness score (0–100)
    // If depressed  → score = non-depressed probability × 100 (lower)
    // If not        → score = non-depressed probability × 100 (higher)
    final overallScore =
    (pred.probNonDepressed * 100).clamp(0.0, 100.0);

    return AnalysisResult(
      sessionId: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      depression: depression,
      sentiment: sentiment,
      overallEmotionalScore: overallScore,
      audioFileName: audioFileName,
      // Truncate transcript to 120 chars for preview
      transcriptPreview: apiResponse.transcript.length > 120
          ? '${apiResponse.transcript.substring(0, 120)}...'
          : apiResponse.transcript,
    );
  }

  factory AnalysisResult.fromTextApi(
      Map<String, dynamic> json,
      ) {

    final sentiment =
    json['sentiment'];

    final depression =
    json['depression'];

    return AnalysisResult(

      sessionId:
      'text_${DateTime.now().millisecondsSinceEpoch}',

      timestamp:
      DateTime.now(),

      depression:
      DepressionResult(

        label:
        depression['label']
            .toString()
            .toLowerCase(),

        confidence:
        (depression['confidence']
        as num)
            .toDouble(),
      ),

      sentiment:
      SentimentResult(

        label:
        sentiment['label']
            .toString(),

        confidence:
        (sentiment['confidence']
        as num)
            .toDouble(),
      ),

      overallEmotionalScore:
      ((depression['confidence']
      as num)
          .toDouble()) *
          100,

      audioFileName:
      'Diary Entry',

      transcriptPreview:
      json['original_text']
          .toString(),
    );
  }
// ══════════════════════════════════════════════════════════════════
}

class DepressionResult {
  // API will return: { "label": "depressed" | "not depressed", "confidence": 0.0-1.0 }
  final String label;      // "depressed" or "not depressed"
  final double confidence; // 0.0 to 1.0

  const DepressionResult({required this.label, required this.confidence});

  bool get isDepressed => label.toLowerCase() == 'depressed';
  double get confidencePercent => (confidence * 100);

  // Safe display label (psychologically considerate)
  String get safeDisplayLabel => isDepressed
      ? 'Higher depressive indicators detected'
      : 'Emotional balance within normal range';

  String get confidenceDisplay => '${confidencePercent.toStringAsFixed(1)}%';
}

class SentimentResult {
  // API will return: { "label": "positive" | "negative", "confidence": 0.0-1.0 }
  final String label;      // "positive" or "negative"
  final double confidence; // 0.0 to 1.0

  const SentimentResult({required this.label, required this.confidence});

  bool get isPositive => label.toLowerCase() == 'positive';
  double get confidencePercent => (confidence * 100);
  String get confidenceDisplay => '${confidencePercent.toStringAsFixed(1)}%';
}

// ─────────────────────────────────────────
//  DUMMY SESSION DATA (placeholder until API)
// ─────────────────────────────────────────
final List<AnalysisResult> dummySessions = [
  AnalysisResult(
    sessionId: 'sess_001',
    timestamp: DateTime.now().subtract(const Duration(days: 0)),
    depression: const DepressionResult(label: 'not depressed', confidence: 0.82),
    sentiment: const SentimentResult(label: 'positive', confidence: 0.74),
    overallEmotionalScore: 72.0,
    audioFileName: 'recording_today.mp3',
    transcriptPreview: 'I have been feeling a lot better lately. Work has been manageable and I slept well...',
  ),
  AnalysisResult(
    sessionId: 'sess_002',
    timestamp: DateTime.now().subtract(const Duration(days: 3)),
    depression: const DepressionResult(label: 'depressed', confidence: 0.67),
    sentiment: const SentimentResult(label: 'negative', confidence: 0.71),
    overallEmotionalScore: 38.0,
    audioFileName: 'recording_3daysago.mp3',
    transcriptPreview: 'Everything feels heavy. I could not get out of bed until noon and I skipped my meals...',
  ),
  AnalysisResult(
    sessionId: 'sess_003',
    timestamp: DateTime.now().subtract(const Duration(days: 7)),
    depression: const DepressionResult(label: 'not depressed', confidence: 0.79),
    sentiment: const SentimentResult(label: 'positive', confidence: 0.68),
    overallEmotionalScore: 65.0,
    audioFileName: 'recording_week_ago.mp3',
    transcriptPreview: 'Had a good conversation with a friend today. Feeling more connected to people...',
  ),
  AnalysisResult(
    sessionId: 'sess_004',
    timestamp: DateTime.now().subtract(const Duration(days: 14)),
    depression: const DepressionResult(label: 'depressed', confidence: 0.88),
    sentiment: const SentimentResult(label: 'negative', confidence: 0.83),
    overallEmotionalScore: 22.0,
    audioFileName: 'recording_2weeks.mp3',
    transcriptPreview: 'Cannot concentrate on anything. Feeling completely disconnected from everyone around me...',
  ),
];

// ─────────────────────────────────────────
//  DUMMY PATIENT MODEL
// ─────────────────────────────────────────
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

final List<PatientModel> dummyPatients = [
  PatientModel(
    id: 'p001',
    name: 'Rahul Sharma',
    age: 24,
    gender: 'Male',
    email: 'rahul@example.com',
    joinedDate: DateTime.now().subtract(const Duration(days: 30)),
    sessions: dummySessions,
    hasGrantedAccess: true,
  ),
  PatientModel(
    id: 'p002',
    name: 'Priya Verma',
    age: 28,
    gender: 'Female',
    email: 'priya@example.com',
    joinedDate: DateTime.now().subtract(const Duration(days: 15)),
    sessions: [dummySessions[1], dummySessions[2]],
    hasGrantedAccess: true,
  ),
  PatientModel(
    id: 'p003',
    name: 'Arjun Mehta',
    age: 31,
    gender: 'Male',
    email: 'arjun@example.com',
    joinedDate: DateTime.now().subtract(const Duration(days: 7)),
    sessions: [dummySessions[3]],
    hasGrantedAccess: true,
  ),
  PatientModel(
    id: 'p004',
    name: 'Sneha Patil',
    age: 22,
    gender: 'Female',
    email: 'sneha@example.com',
    joinedDate: DateTime.now().subtract(const Duration(days: 2)),
    sessions: [],
    hasGrantedAccess: false,
  ),
];

// ─────────────────────────────────────────
//  DUMMY DOCTOR VERIFICATION REQUEST
// ─────────────────────────────────────────
class DoctorVerificationRequest {
  final String id;
  final String name;
  final String email;
  final String specialization;
  final String licenseId;
  final String? hospitalName;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime appliedDate;

  const DoctorVerificationRequest({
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

final List<DoctorVerificationRequest> dummyVerificationRequests = [
  DoctorVerificationRequest(
    id: 'vr001',
    name: 'Dr. Anjali Sharma',
    email: 'anjali.sharma@hospital.com',
    specialization: 'Psychiatrist',
    licenseId: 'MCI-2024-8821',
    hospitalName: 'AIIMS Delhi',
    status: 'pending',
    appliedDate: DateTime.now().subtract(const Duration(days: 1)),
  ),
  DoctorVerificationRequest(
    id: 'vr002',
    name: 'Dr. Ravi Rao',
    email: 'ravi.rao@clinic.com',
    specialization: 'Clinical Psychologist',
    licenseId: 'RCI-2024-4455',
    hospitalName: 'Mind Care Clinic',
    status: 'pending',
    appliedDate: DateTime.now().subtract(const Duration(days: 2)),
  ),
  DoctorVerificationRequest(
    id: 'vr003',
    name: 'Dr. Meena Pillai',
    email: 'meena@neuro.com',
    specialization: 'Neurologist',
    licenseId: 'MCI-2023-7760',
    status: 'approved',
    appliedDate: DateTime.now().subtract(const Duration(days: 10)),
  ),
];

// ─────────────────────────────────────────
//  DUMMY MOOD DATA (chart points)
// ─────────────────────────────────────────
final List<Map<String, dynamic>> dummyMoodTrend = [
  {'day': 'Mon', 'score': 65.0},
  {'day': 'Tue', 'score': 38.0},
  {'day': 'Wed', 'score': 55.0},
  {'day': 'Thu', 'score': 72.0},
  {'day': 'Fri', 'score': 48.0},
  {'day': 'Sat', 'score': 80.0},
  {'day': 'Sun', 'score': 74.0},
];

// ─────────────────────────────────────────
//  ONBOARDING SLIDES DATA
// ─────────────────────────────────────────
class OnboardingSlide {
  final String icon;
  final String title;
  final String description;

  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}

final List<OnboardingSlide> onboardingSlides = [
  const OnboardingSlide(
    icon: '🎙️',
    title: 'Record Your Voice',
    description:
    'Simply record a short audio of yourself speaking naturally. Our AI analyses speech patterns for emotional indicators.',
  ),
  const OnboardingSlide(
    icon: '📝',
    title: 'Upload Your Transcript',
    description:
    'Optionally upload a text transcript. Combining text and audio gives you more accurate and holistic emotional insights.',
  ),
  const OnboardingSlide(
    icon: '🧠',
    title: 'AI-Powered Insights',
    description:
    'Our multimodal model analyses your audio and text to provide a clear emotional wellness report — private and secure.',
  ),
];
