import 'dart:typed_data';

import 'package:dio/dio.dart';

final Dio dio = Dio();

const String baseUrl = 'http://127.0.0.1:8000';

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

  factory FusionPrediction.fromJson(
      Map<String, dynamic> json,
      ) {
    final probs =
    json['probabilities']
    as Map<String, dynamic>?;

    final prediction =
        json['prediction']
            ?.toString()
            .toLowerCase()
            .trim() ??
            '';

    return FusionPrediction(
      isDepressed:
      prediction.contains('depressed') &&
          !prediction.contains('non'),

      confidence:
      (json['confidence'] as num?)
          ?.toDouble() ??
          0.0,

      probDepressed:
      (probs?['depressed'] as num?)
          ?.toDouble() ??
          0.0,

      probNonDepressed:
      (probs?['non_depressed']
      as num?)
          ?.toDouble() ??
          0.0,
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

  factory FusionApiResponse.fromJson(
      Map<String, dynamic> json,
      ) {

    // =========================
    // DEBUG FULL RESPONSE
    // =========================

    print('FULL JSON RESPONSE:');
    print(json);

    // =========================
    // CHECK BACKEND ERROR
    // =========================

    if (json['error'] != null) {

      throw Exception(
        json['error'].toString(),
      );
    }

    // =========================
    // CHECK fusion_prediction
    // =========================

    if (json['fusion_prediction'] == null) {

      throw Exception(
        'fusion_prediction missing from API response',
      );
    }

    // =========================
    // CHECK sentiment
    // =========================

    if (json['sentiment'] == null) {

      throw Exception(
        'sentiment missing from API response',
      );
    }

    final sentiment =
    json['sentiment']
    as Map<String, dynamic>;

    return FusionApiResponse(

      transcript:
      json['transcript']
          ?.toString() ??
          '',

      cleanedText:
      json['cleaned_text']
          ?.toString() ??
          '',

      fusionPrediction:
      FusionPrediction.fromJson(
        json['fusion_prediction']
        as Map<String, dynamic>,
      ),

      sentimentLabel:
      sentiment['label']
          ?.toString() ??
          '',

      sentimentConfidence:
      (sentiment['confidence']
      as num?)
          ?.toDouble() ??
          0.0,
    );
  }
}

Future<FusionApiResponse>
predictFusionFile(
    String filePath,
    ) async {
  try {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
      ),
    });

    final response = await dio.post(
      '$baseUrl/predict-fusion',
      data: formData,
    );

    print('API RESPONSE:');
    print(response.data);

    return FusionApiResponse.fromJson(
      response.data,
    );
  } catch (e) {
    print('API ERROR: $e');
    rethrow;
  }
}

Future<FusionApiResponse>
predictFusionBytes(
    Uint8List bytes,
    String filename,
    ) async {
  try {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
      ),
    });

    final response = await dio.post(
      '$baseUrl/predict-fusion',
      data: formData,
    );

    print('API RESPONSE:');
    print(response.data);

    return FusionApiResponse.fromJson(
      response.data,
    );
  } catch (e) {
    print('API ERROR: $e');
    rethrow;
  }
}
Future<List<dynamic>>
fetchTrendData() async {

  try {

    final response = await dio.get(
      '$baseUrl/sessions/trend',
    );

    print('TREND RESPONSE:');

    print(response.data);

    return response.data;

  } catch (e) {

    print('TREND ERROR: $e');

    rethrow;
  }
}

Future<Map<String, dynamic>>
predictText(
    String text,
    ) async {

  try {

    final response = await dio.post(

      '$baseUrl/predict-text',

      data: {
        "text": text,
      },
    );

    print('\nTEXT API RESPONSE:');

    print(response.data);

    return response.data;

  } catch (e) {

    print('\nTEXT API ERROR:');

    print(e);

    rethrow;
  }
}