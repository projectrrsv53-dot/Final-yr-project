// // lib/providers/analysis_provider.dart
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/dummy_data.dart';
// import 'package:file_picker/file_picker.dart';
// import '../services/api_service.dart';
// enum AnalysisStatus { idle, uploading, processing, completed, error }
//
// class AnalysisState {
//   // The picked audio file (real File, not just the name)
//   final PlatformFile? audioFile;
//   final AnalysisStatus status;
//   final String? audioFileName;
//   final String? transcriptText;
//   final AnalysisResult? result;
//   final String? errorMessage;
//   final double processingProgress; // 0.0 to 1.0
//
//
//   const AnalysisState({
//     this.status = AnalysisStatus.idle,
//     this.audioFile,
//     this.audioFileName,
//     this.transcriptText,
//     this.result,
//     this.errorMessage,
//     this.processingProgress = 0.0,
//   });
//
//   AnalysisState copyWith({
//     AnalysisStatus? status,
//     PlatformFile? audioFile,
//     String? audioFileName,
//     String? transcriptText,
//     AnalysisResult? result,
//     String? errorMessage,
//     double? processingProgress,
//   }) {
//     return AnalysisState(
//       status: status ?? this.status,
//       audioFile: audioFile ?? this.audioFile,
//       audioFileName: audioFileName ?? this.audioFileName,
//       transcriptText: transcriptText ?? this.transcriptText,
//       result: result ?? this.result,
//       errorMessage: errorMessage ?? this.errorMessage,
//       processingProgress: processingProgress ?? this.processingProgress,
//     );
//   }
//   bool get hasAudio => audioFile != null;
//   // bool get hasAudio => audioFileName != null;
//   bool get hasTranscript => transcriptText != null && transcriptText!.isNotEmpty;
//   bool get canAnalyse => hasAudio || hasTranscript;
// }
//
// class AnalysisNotifier extends StateNotifier<AnalysisState> {
//   AnalysisNotifier() : super(const AnalysisState());
//
//   // void setAudioFile(String fileName) {
//   //   state = state.copyWith(audioFileName: fileName);
//   // }
//   void setAudioFile(PlatformFile  file) {
//     state = state.copyWith(
//       audioFile: file,
//       audioFileName: file.name,
//     );
//   }
//
//   void setTranscript(String text) {
//     state = state.copyWith(transcriptText: text);
//   }
//
//   void clearAudio() {
//     state = AnalysisState(transcriptText: state.transcriptText);
//   }
//
//   // void clearTranscript() {
//   //   state = AnalysisState(audioFileName: state.audioFileName);
//   // }
//   void clearTranscript() {
//     state = AnalysisState(
//       audioFile: state.audioFile,
//       audioFileName: state.audioFileName,
//     );
//   }
//
//   // Future<void> runAnalysis() async {
//   //   if (!state.canAnalyse) return;
//   //
//   //   state = state.copyWith(status: AnalysisStatus.uploading, processingProgress: 0.0);
//   //   await Future.delayed(const Duration(milliseconds: 800));
//   //
//   //   state = state.copyWith(status: AnalysisStatus.processing, processingProgress: 0.25);
//   //   await Future.delayed(const Duration(milliseconds: 1000));
//   //
//   //   state = state.copyWith(processingProgress: 0.55);
//   //   await Future.delayed(const Duration(milliseconds: 1200));
//   //
//   //   state = state.copyWith(processingProgress: 0.80);
//   //   await Future.delayed(const Duration(milliseconds: 800));
//   //
//   //   state = state.copyWith(processingProgress: 1.0);
//   //   await Future.delayed(const Duration(milliseconds: 500));
//   //
//   //   // Use dummy result — replace with real API call later
//   //   state = state.copyWith(
//   //     status: AnalysisStatus.completed,
//   //     result: dummySessions.first,
//   //     processingProgress: 1.0,
//   //   );
//   // }
//   Future<void> runAnalysis() async {
//     if (!state.canAnalyse) return;
//
//     final file = state.audioFile!;
//     final fileName = state.audioFileName ?? file.;
//
//     try {
//       // Step 1 – uploading
//       state = state.copyWith(
//         status: AnalysisStatus.uploading,
//         processingProgress: 0.05,
//         errorMessage: null,
//       );
//
//       // Step 2 – show progress ticks while the server is working
//       //          (the actual call is async; we advance the bar in parallel)
//       final progressFuture = _advanceProgress();
//       final apiFuture = predictFusion(file);
//
//       // Wait for API; progress animation runs concurrently
//       final apiResponse = await apiFuture;
//       await progressFuture; // let the bar finish if API was fast
//
//       // Step 3 – map API response → AnalysisResult
//       final result = AnalysisResult.fromFusionApi(
//         apiResponse: apiResponse,
//         audioFileName: fileName,
//       );
//
//       state = state.copyWith(
//         status: AnalysisStatus.completed,
//         result: result,
//         processingProgress: 1.0,
//       );
//     } catch (e) {
//       state = state.copyWith(
//         status: AnalysisStatus.error,
//         errorMessage: e.toString(),
//         processingProgress: 0.0,
//       );
//     }
//   }
//   // Simulates smooth progress bar while the server processes audio.
//   // Stops at 0.92 so the final jump to 1.0 happens on API success.
//   Future<void> _advanceProgress() async {
//     final steps = [
//       (0.15, 600),
//       (0.30, 800),
//       (0.50, 1000),
//       (0.65, 800),
//       (0.80, 600),
//       (0.92, 500),
//     ];
//     for (final (target, ms) in steps) {
//       await Future.delayed(Duration(milliseconds: ms));
//       if (state.status == AnalysisStatus.error) return; // stop on error
//       state = state.copyWith(
//         status: AnalysisStatus.processing,
//         processingProgress: target,
//       );
//     }
//   }
//
//   void reset() {
//     state = const AnalysisState();
//   }
// }
//
// final analysisProvider = StateNotifierProvider<AnalysisNotifier, AnalysisState>(
//       (ref) => AnalysisNotifier(),
// );
//
// // Sessions history provider
// final sessionHistoryProvider = Provider<List<AnalysisResult>>((ref) {
//   return dummySessions;
// });


import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dummy_data.dart';
import '../services/api_service.dart';
import '../services/api_service.dart';

import '../models/mood_point.dart';
enum AnalysisStatus {
  idle,
  uploading,
  processing,
  completed,
  error,
}

class AnalysisState {
  final PlatformFile? audioFile;
  final AnalysisStatus status;
  final String? audioFileName;
  final String? transcriptText;
  final AnalysisResult? result;
  final String? errorMessage;
  final double processingProgress;

  const AnalysisState({
    this.audioFile,
    this.status = AnalysisStatus.idle,
    this.audioFileName,
    this.transcriptText,
    this.result,
    this.errorMessage,
    this.processingProgress = 0.0,
  });

  AnalysisState copyWith({
    PlatformFile? audioFile,
    AnalysisStatus? status,
    String? audioFileName,
    String? transcriptText,
    AnalysisResult? result,
    String? errorMessage,
    double? processingProgress,
  }) {
    return AnalysisState(
      audioFile: audioFile ?? this.audioFile,
      status: status ?? this.status,
      audioFileName: audioFileName ?? this.audioFileName,
      transcriptText: transcriptText ?? this.transcriptText,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      processingProgress:
      processingProgress ?? this.processingProgress,
    );
  }

  bool get hasAudio => audioFile != null;

  bool get hasTranscript =>
      transcriptText != null &&
          transcriptText!.trim().isNotEmpty;

  bool get canAnalyse => hasAudio || hasTranscript;
}

class AnalysisNotifier
    extends StateNotifier<AnalysisState> {
  AnalysisNotifier() : super(const AnalysisState());

  void setAudioFile(PlatformFile file) {
    state = state.copyWith(
      audioFile: file,
      audioFileName: file.name,
    );
  }

  void setTranscript(String text) {
    state = state.copyWith(
      transcriptText: text,
    );
  }

  void clearAudio() {
    state = AnalysisState(
      transcriptText: state.transcriptText,
    );
  }

  void clearTranscript() {
    state = AnalysisState(
      audioFile: state.audioFile,
      audioFileName: state.audioFileName,
    );
  }

  Future<void> runAnalysis() async {
    if (!state.canAnalyse) return;

    try {
      state = state.copyWith(
        status: AnalysisStatus.uploading,
        processingProgress: 0.05,
        errorMessage: null,
      );

      final pickedFile = state.audioFile!;

      final progressFuture = _advanceProgress();

      FusionApiResponse apiResponse;

      // =========================
      // WEB
      // =========================
      if (pickedFile.bytes != null) {
        apiResponse = await predictFusionBytes(
          pickedFile.bytes!,
          pickedFile.name,
        );
      }

      // =========================
      // MOBILE / DESKTOP
      // =========================
      else if (pickedFile.path != null) {
        apiResponse = await predictFusionFile(
          pickedFile.path!,
        );
      } else {
        throw Exception(
          'Invalid audio file selected',
        );
      }

      await progressFuture;

      final result = AnalysisResult.fromFusionApi(
        apiResponse: apiResponse,
        audioFileName: pickedFile.name,
      );

      state = state.copyWith(
        status: AnalysisStatus.completed,
        result: result,
        processingProgress: 1.0,
      );
    } catch (e) {
      state = state.copyWith(
        status: AnalysisStatus.error,
        errorMessage: e.toString(),
        processingProgress: 0.0,
      );
    }
  }

  Future<void> runTextAnalysis() async {

    if (!state.hasTranscript) return;

    try {

      state = state.copyWith(

        status:
        AnalysisStatus.uploading,

        processingProgress: 0.05,

        errorMessage: null,
      );

      final progressFuture =
      _advanceProgress();

      final response =
      await predictText(
        state.transcriptText!,
      );

      await progressFuture;

      final result =
      AnalysisResult.fromTextApi(
        response,
      );

      state = state.copyWith(

        status:
        AnalysisStatus.completed,

        result: result,

        processingProgress: 1.0,
      );

    } catch (e) {

      state = state.copyWith(

        status:
        AnalysisStatus.error,

        errorMessage:
        e.toString(),

        processingProgress: 0.0,
      );
    }
  }

  Future<void> _advanceProgress() async {
    final steps = [
      (0.15, 600),
      (0.30, 800),
      (0.50, 1000),
      (0.65, 800),
      (0.80, 600),
      (0.92, 500),
    ];

    for (final (target, ms) in steps) {
      await Future.delayed(
        Duration(milliseconds: ms),
      );

      if (state.status ==
          AnalysisStatus.error) {
        return;
      }

      state = state.copyWith(
        status: AnalysisStatus.processing,
        processingProgress: target,
      );
    }
  }

  void reset() {
    state = const AnalysisState();
  }
}

final analysisProvider =
StateNotifierProvider<
    AnalysisNotifier,
    AnalysisState>(
      (ref) => AnalysisNotifier(),
);

final sessionHistoryProvider =
Provider<List<AnalysisResult>>(
      (ref) => dummySessions,
);

final moodTrendProvider =
FutureProvider<List<MoodPoint>>((
    ref,
    ) async {

  final data =
  await fetchTrendData();

  return data.map<MoodPoint>((e) {

    return MoodPoint.fromJson(e);

  }).toList();
});