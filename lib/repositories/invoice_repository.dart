import '../models/invoice_model.dart';
import '../models/payment_model.dart';
import '../services/api_service.dart';

class InvoiceRepository {
  Future<List<InvoiceModel>> fetchInvoices() async {
    final response = await ApiService.get('/invoices');
    List<dynamic> list = response is List ? response : (response['data'] ?? []);
    return list.map((item) => InvoiceModel.fromJson(item)).toList();
  }

  Future<InvoiceModel> getInvoiceById(String id) async {
    final response = await ApiService.get('/invoices/$id');
    final dataMap = response is Map && response.containsKey('data')
        ? response['data']
        : response;
    return InvoiceModel.fromJson(dataMap);
  }

  Future<InvoiceModel> createInvoice(Map<String, dynamic> data) async {
    final response = await ApiService.post('/invoices', data);
    final dataMap = response is Map
        ? (response['data'] ?? response['invoice'] ?? response)
        : response;
    return InvoiceModel.fromJson(dataMap);
  }

  Future<PaymentModel> recordPayment(Map<String, dynamic> data) async {
    final response = await ApiService.post('/payments', data);
    final dataMap = response is Map
        ? (response['data']?['payment'] ??
              response['payment'] ??
              response['data'] ??
              response)
        : response;
    return PaymentModel.fromJson(dataMap);
  }
}
