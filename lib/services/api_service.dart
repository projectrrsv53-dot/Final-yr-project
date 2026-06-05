import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/analysis_result.dart';
import '../models/analysis_history_model.dart';

class FusionPrediction {
  final bool isDepressed;
  final double confidence;
  final double probDepressed;
  final double probNonDepressed;

  FusionPrediction({
    required this.isDepressed,
    required this.confidence,
    required this.probDepressed,
    required this.probNonDepressed,
  });

  factory FusionPrediction.fromJson(Map<String, dynamic> json) {
    final probs = json['probabilities'] as Map<String, dynamic>?;
    final prediction = json['prediction']?.toString().toLowerCase().trim() ?? '';

    return FusionPrediction(
      isDepressed: prediction.contains('depressed') && !prediction.contains('non'),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      probDepressed: (probs?['depressed'] as num?)?.toDouble() ?? 0.0,
      probNonDepressed: (probs?['non_depressed'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class FusionApiResponse {
  final String transcript;
  final String cleanedText;
  final FusionPrediction fusionPrediction;
  final String sentimentLabel;
  final double sentimentConfidence;

  FusionApiResponse({
    required this.transcript,
    required this.cleanedText,
    required this.fusionPrediction,
    required this.sentimentLabel,
    required this.sentimentConfidence,
  });

  factory FusionApiResponse.fromJson(Map<String, dynamic> json) {
    print('FULL JSON RESPONSE:');
    print(json);

    if (json['error'] != null) {
      throw Exception(json['error'].toString());
    }

    if (json['fusion_prediction'] == null) {
      throw Exception('fusion_prediction missing from API response');
    }

    if (json['sentiment'] == null) {
      throw Exception('sentiment missing from API response');
    }

    final sentiment = json['sentiment'] as Map<String, dynamic>;

    return FusionApiResponse(
      transcript: json['transcript']?.toString() ?? '',
      cleanedText: json['cleaned_text']?.toString() ?? '',
      fusionPrediction: FusionPrediction.fromJson(json['fusion_prediction'] as Map<String, dynamic>),
      sentimentLabel: sentiment['label']?.toString() ?? '',
      sentimentConfidence: (sentiment['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ApiService {
  final Dio _dio = Dio();
  static const String _baseUrl = 'http://10.0.2.2:8000';

  Future<FusionApiResponse> predictFusionFile(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        '$_baseUrl/predict-fusion',
        data: formData,
      );

      print('API RESPONSE:');
      print(response.data);

      return FusionApiResponse.fromJson(response.data);
    } catch (e) {
      print('API ERROR: $e');
      rethrow;
    }
  }

  Future<FusionApiResponse> predictFusionBytes(Uint8List bytes, String filename) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      });

      final response = await _dio.post(
        '$_baseUrl/predict-fusion',
        data: formData,
      );

      print('API RESPONSE:');
      print(response.data);

      return FusionApiResponse.fromJson(response.data);
    } catch (e) {
      print('API ERROR: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> fetchTrendData() async {
    try {
      final response = await _dio.get('$_baseUrl/sessions/trend');
      print('TREND RESPONSE:');
      print(response.data);
      return response.data;
    } catch (e) {
      print('TREND ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predictText(String text) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/predict-text',
        data: {"text": text},
      );
      print('\nTEXT API RESPONSE:');
      print(response.data);
      return response.data;
    } catch (e) {
      print('\nTEXT API ERROR: $e');
      rethrow;
    }
  }

  Future<void> saveAnalysis({
    required String patientId,
    required AnalysisResult result,
    required String type,
  }) async {
    try {
      await _dio.post(
        '$_baseUrl/analysis/save',
        data: {
          'patient_id': patientId,
          'analysis_type': type,
          'depression_score': result.depression.confidence * 100,
          'risk_level': result.depression.label,
          'transcript': result.transcriptPreview,
          'recommendation': result.depression.isDepressed
              ? 'Professional support recommended'
              : 'Maintain healthy emotional habits',
        },
      );
    } catch (e) {
      print('SAVE ANALYSIS ERROR: $e');
      rethrow;
    }
  }

  Future<List<AnalysisHistoryModel>> fetchPatientHistory(String patientId) async {
    try {
      final response = await _dio.get('$_baseUrl/patient/history/$patientId');
      return (response.data as List)
          .map((e) => AnalysisHistoryModel.fromJson(e))
          .toList();
    } catch (e) {
      print('FETCH HISTORY ERROR: $e');
      rethrow;
    }
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// Keeping top-level functions for backward compatibility if needed, 
// but redirecting them to the class instance
final _api = ApiService();
Future<FusionApiResponse> predictFusionFile(String filePath) => _api.predictFusionFile(filePath);
Future<FusionApiResponse> predictFusionBytes(Uint8List bytes, String filename) => _api.predictFusionBytes(bytes, filename);
Future<List<dynamic>> fetchTrendData() => _api.fetchTrendData();
Future<Map<String, dynamic>> predictText(String text) => _api.predictText(text);
Future<List<AnalysisHistoryModel>> fetchPatientHistory(String patientId) => _api.fetchPatientHistory(patientId);
