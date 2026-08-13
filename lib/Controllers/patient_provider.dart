import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../repositories/patient_repository.dart';

class PatientViewModel extends ChangeNotifier {
  final PatientRepository _repository = PatientRepository();
  List<PatientModel> _patients = [];
  List<PatientModel> _allPatients = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalPatients = 0;
  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalPatients => _totalPatients;

  Future<void> fetchPatients({String? query, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    if (query != null) _searchQuery = query;
    _currentPage = page;
    notifyListeners();
    try {
      final res = await _repository.fetchPatients(
        search: _searchQuery,
        page: _currentPage,
        limit: 10,
      );
      _patients = res['patients'] as List<PatientModel>;
      _allPatients = List<PatientModel>.from(res['patients']);
      _patients = List<PatientModel>.from(_allPatients);
      final pagination = res['pagination'] as Map<String, dynamic>;
      _totalPages = pagination['totalPages'] ?? 1;
      _totalPatients = pagination['total'] ?? _patients.length;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPatients() async {
    await fetchPatients(page: 1);
  }

  Future<bool> addPatient(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newPatient = await _repository.addPatient(data);
      _patients.insert(0, newPatient);
      _allPatients.insert(0, newPatient);
      _totalPatients++;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePatient(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _repository.updatePatient(id, data);
      final idx = _patients.indexWhere((p) => p.id == id);
      if (idx != -1) {
        _patients[idx] = updated;
      }
      final allIdx = _allPatients.indexWhere((p) => p.id == id);
      if (allIdx != -1) {
        _allPatients[allIdx] = updated;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePatient(String id) async {
    try {
      await _repository.deletePatient(id);
      _patients.removeWhere((p) => p.id == id);
      _allPatients.removeWhere((p) => p.id == id);
      _totalPatients--;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void searchPatients(String query) {
    if (query.isEmpty) {
      _patients = List.from(_allPatients);
    } else {
      _patients = _allPatients.where((patient) {
        return patient.fullName.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }
}
