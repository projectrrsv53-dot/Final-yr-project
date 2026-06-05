import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/patient_model.dart';
import '../services/doctor_service.dart';

final doctorPatientsProvider = FutureProvider<List<PatientModel>>((ref) async {
  return await DoctorService.getMyPatients();
});
