import '../models/patient_model.dart';
import '../services/api_service.dart';

class PatientRepository {
  Future<Map<String, dynamic>> fetchPatients({
    String search = '',
    int page = 1,
    int limit = 10,
  }) async {
    final response = await ApiService.get(
      '/patients?search=$search&page=$page&limit=$limit',
    );
    List<dynamic> rawList = response is List
        ? response
        : (response is Map && response['data'] is List ? response['data'] : []);
    List<PatientModel> patients = rawList
        .map((e) => PatientModel.fromJson(e))
        .toList();
    return {
      'patients': patients,
      'pagination': {'total': patients.length, 'totalPages': 1},
    };
  }

  Future<PatientModel> getPatientById(String id) async {
    final response = await ApiService.get('/patients/$id');
    final dataMap = response is Map && response.containsKey('data')
        ? response['data']
        : response;
    return PatientModel.fromJson(dataMap);
  }

  Future<PatientModel> addPatient(Map<String, dynamic> data) async {
    final response = await ApiService.post('/patients', data);
    final dataMap = response is Map
        ? (response['data'] ?? response['patient'] ?? response)
        : response;
    return PatientModel.fromJson(dataMap);
  }

  Future<PatientModel> updatePatient(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await ApiService.patch('/patients/$id', data);
    final dataMap = response is Map
        ? (response['data'] ?? response['patient'] ?? response)
        : response;
    return PatientModel.fromJson(dataMap);
  }

  Future<void> deletePatient(String id) async {
    await ApiService.delete('/patients/$id');
  }
}
