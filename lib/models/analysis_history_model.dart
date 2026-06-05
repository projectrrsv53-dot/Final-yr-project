class AnalysisHistoryModel {

  final String id;

  final double score;

  final String riskLevel;

  final String analysisType;

  final String transcript;

  final String recommendation;

  final DateTime createdAt;

  AnalysisHistoryModel({
    required this.id,
    required this.score,
    required this.riskLevel,
    required this.analysisType,
    required this.transcript,
    required this.recommendation,
    required this.createdAt,
  });

  factory AnalysisHistoryModel.fromJson(
      Map<String, dynamic> json,
      ) {

    return AnalysisHistoryModel(

      id: json['_id'].toString(),

      score: (json['depression_score'] as num)
          .toDouble(),

      riskLevel: json['risk_level'] ?? '',

      analysisType:
      json['analysis_type'] ?? '',

      transcript:
      json['transcript'] ?? '',

      recommendation:
      json['recommendation'] ?? '',

      createdAt: DateTime.parse(
        json['created_at'],
      ),
    );
  }
}