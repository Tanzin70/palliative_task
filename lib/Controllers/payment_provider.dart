import 'package:flutter/material.dart';
import '../repositories/invoice_repository.dart';

class PaymentViewModel extends ChangeNotifier {
  final InvoiceRepository _repository = InvoiceRepository();
  bool _isLoading = false;
  String? _errorMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Future<bool> recordPayment({
    required String invoiceId,
    required double amount,
    required String paymentMethod,
    required String paymentDate,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final invIdInt = int.tryParse(invoiceId) ?? invoiceId;
      await _repository.recordPayment({
        'invoice_id': invIdInt,
        'amount': amount,
        'payment_method': paymentMethod,
        'payment_date': paymentDate,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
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
}
