class PaymentModel {
  final String id;
  final String invoiceId;
  final String invoiceNumber;
  final String patientName;
  final double amount;
  final String paymentMethod;
  final String paymentDate;
  final String transactionRef;
  final String? notes;

  PaymentModel({
    required this.id,
    required this.invoiceId,
    required this.invoiceNumber,
    required this.patientName,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDate,
    required this.transactionRef,
    this.notes,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: (json['id'] ?? '').toString(),
      invoiceId: (json['invoice_id'] ?? json['invoiceId'] ?? '').toString(),
      invoiceNumber: json['invoice_number'] ?? json['invoiceNumber'] ?? '',
      patientName: json['patient_name'] ?? json['patientName'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      paymentMethod: json['payment_method'] ?? json['paymentMethod'] ?? 'Cash',
      paymentDate: json['payment_date'] ?? json['paymentDate'] ?? '',
      transactionRef: json['transaction_ref'] ?? json['transactionRef'] ?? '',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'invoiceNumber': invoiceNumber,
      'patientName': patientName,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate,
      'transactionRef': transactionRef,
      'notes': notes,
    };
  }
}
