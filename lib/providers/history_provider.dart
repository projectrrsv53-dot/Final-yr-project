import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/analysis_history_model.dart';

final historyProvider = FutureProvider<List<AnalysisHistoryModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.fetchPatientHistory('patient_001');
});
