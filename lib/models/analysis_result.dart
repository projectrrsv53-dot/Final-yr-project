import '../services/api_service.dart';

class AnalysisResult {
  final String sessionId;
  final DateTime timestamp;
  final DepressionResult depression;
  final SentimentResult sentiment;
  final double overallEmotionalScore;
  final String audioFileName;
  final String transcriptPreview;
  final String? doctorNotes;
  final String? doctorFeedback;

  const AnalysisResult({
    required this.sessionId,
    required this.timestamp,
    required this.depression,
    required this.sentiment,
    required this.overallEmotionalScore,
    required this.audioFileName,
    required this.transcriptPreview,
    this.doctorNotes,
    this.doctorFeedback,
  });

  factory AnalysisResult.fromFusionApi({
    required FusionApiResponse apiResponse,
    required String audioFileName,
  }) {
    final pred = apiResponse.fusionPrediction;
    final depression = DepressionResult(
      label: pred.isDepressed ? 'depressed' : 'not depressed',
      confidence: pred.confidence,
    );
    final sentiment = SentimentResult(
      label: apiResponse.sentimentLabel,
      confidence: apiResponse.sentimentConfidence,
    );
    final overallScore = (pred.probNonDepressed * 100).clamp(0.0, 100.0);

    return AnalysisResult(
      sessionId: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      depression: depression,
      sentiment: sentiment,
      overallEmotionalScore: overallScore,
      audioFileName: audioFileName,
      transcriptPreview: apiResponse.transcript.length > 120
          ? '${apiResponse.transcript.substring(0, 120)}...'
          : apiResponse.transcript,
    );
  }

  factory AnalysisResult.fromTextApi(Map<String, dynamic> json) {
    final sentiment = json['sentiment'];
    final depression = json['depression'];

    return AnalysisResult(
      sessionId: 'text_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      depression: DepressionResult(
        label: depression['label'].toString().toLowerCase(),
        confidence: (depression['confidence'] as num).toDouble(),
      ),
      sentiment: SentimentResult(
        label: sentiment['label'].toString(),
        confidence: (sentiment['confidence'] as num).toDouble(),
      ),
      overallEmotionalScore: ((depression['confidence'] as num).toDouble()) * 100,
      audioFileName: 'Diary Entry',
      transcriptPreview: json['original_text'].toString(),
    );
  }

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      sessionId: json['session_id'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      depression: DepressionResult(
        label: json['depression_label'] ?? 'not depressed',
        confidence: (json['depression_confidence'] as num? ?? 0.0).toDouble(),
      ),
      sentiment: SentimentResult(
        label: json['sentiment_label'] ?? 'positive',
        confidence: (json['sentiment_confidence'] as num? ?? 0.0).toDouble(),
      ),
      overallEmotionalScore: (json['overall_score'] as num? ?? 0.0).toDouble(),
      audioFileName: json['audio_file'] ?? 'N/A',
      transcriptPreview: json['transcript'] ?? '',
    );
  }
}

class DepressionResult {
  final String label;
  final double confidence;

  const DepressionResult({required this.label, required this.confidence});

  bool get isDepressed => label.toLowerCase() == 'depressed';
  double get confidencePercent => (confidence * 100);
  String get safeDisplayLabel => isDepressed
      ? 'Higher depressive indicators detected'
      : 'Emotional balance within normal range';
  String get confidenceDisplay => '${confidencePercent.toStringAsFixed(1)}%';
}

class SentimentResult {
  final String label;
  final double confidence;

  const SentimentResult({required this.label, required this.confidence});

  bool get isPositive => label.toLowerCase() == 'positive';
  double get confidencePercent => (confidence * 100);
  String get confidenceDisplay => '${confidencePercent.toStringAsFixed(1)}%';
}
