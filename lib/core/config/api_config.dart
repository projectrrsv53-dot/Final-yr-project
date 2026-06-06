class ApiConfig {
  // Use 10.0.2.2:8000 for local development on laptop
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // Auth Endpoints
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String doctors = '$baseUrl/doctors';

  // Admin Endpoints
  static const String adminPendingDoctors = '$baseUrl/admin/pending-doctors';
  static const String adminVerifyDoctor = '$baseUrl/admin/verify-doctor';
  static const String adminRejectDoctor = '$baseUrl/admin/reject-doctor';
  static const String adminPatients = '$baseUrl/admin/patients';
  static const String adminReports = '$baseUrl/admin/reports';
  static const String adminDashboardStats =
      '$baseUrl/admin/dashboard-stats';
  static const String adminVerificationStats =
      '$baseUrl/admin/verification-stats';
  // Analysis Endpoints
  static const String predictAudio = '$baseUrl/predict-audio';
}
