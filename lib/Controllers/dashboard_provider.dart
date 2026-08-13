import 'package:flutter/material.dart';

class DashboardViewModel extends ChangeNotifier {
  final bool _isLoading = false;
  String? _errorMessage;
  final Map<String, dynamic> _dashboardData = {};
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get dashboardData => _dashboardData;
  int get totalPatients => _dashboardData['totalPatients'] ?? 0;
  int get activePatients => _dashboardData['activePatients'] ?? 0;
  int get totalInvoices => _dashboardData['totalInvoices'] ?? 0;
  double get totalRevenue =>
      (_dashboardData['totalRevenue'] as num?)?.toDouble() ?? 0.0;
  double get pendingRevenue =>
      (_dashboardData['pendingRevenue'] as num?)?.toDouble() ?? 0.0;

  void addRevenue(double amount) {
    _dashboardData['totalRevenue'] =
        (_dashboardData['totalRevenue'] ?? 0) + amount;
    notifyListeners();
  }
}
