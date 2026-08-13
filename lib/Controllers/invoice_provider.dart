import 'package:flutter/material.dart';
import '../models/invoice_model.dart';
import '../repositories/invoice_repository.dart';

class InvoiceViewModel extends ChangeNotifier {
  final InvoiceRepository _repository = InvoiceRepository();
  List<InvoiceModel> _invoices = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<InvoiceModel> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get totalRevenue {
    return _invoices.fold(0.0, (sum, invoice) => sum + invoice.totalAmount);
  }

  int get totalInvoices {
    return _invoices.length;
  }

  Future<void> fetchInvoices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _invoices = await _repository.fetchInvoices();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createInvoice(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newInvoice = await _repository.createInvoice(data);
      _invoices.insert(0, newInvoice);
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

  void updateInvoiceLocally(
    String invoiceId,
    double paidAmount,
    String newStatus,
  ) {
    final idx = _invoices.indexWhere((i) => i.id == invoiceId);
    if (idx != -1) {
      final old = _invoices[idx];
      _invoices[idx] = InvoiceModel(
        id: old.id,
        invoiceNumber: old.invoiceNumber,
        patientId: old.patientId,
        patientName: old.patientName,
        issueDate: old.issueDate,
        dueDate: old.dueDate,
        items: old.items,
        subtotal: old.subtotal,
        tax: old.tax,
        totalAmount: old.totalAmount,
        paidAmount: old.paidAmount + paidAmount,
        status: newStatus,
        notes: old.notes,
      );
      notifyListeners();
    }
  }
}
