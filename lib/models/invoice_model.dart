class InvoiceItemModel {
  final String id;
  final String invoiceId;
  final String description;
  final int quantity;
  final double unitPrice;
  final double amount;

  InvoiceItemModel({
    required this.id,
    required this.invoiceId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id']?.toString() ?? '',
      invoiceId:
          json['invoice_id']?.toString() ?? json['invoiceId']?.toString() ?? '',
      description: json['item_name'] ?? json['description'] ?? '',
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse(json['quantity']?.toString() ?? '') ?? 1,
      unitPrice:
          double.tryParse(
            json['unit_price']?.toString() ??
                json['unitPrice']?.toString() ??
                '',
          ) ??
          0.0,
      amount:
          double.tryParse(
            json['total_price']?.toString() ?? json['amount']?.toString() ?? '',
          ) ??
          0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'item_name': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': amount,
    };
  }
}

class InvoiceModel {
  final String id;
  final String invoiceNumber;
  final String patientId;
  final String patientName;
  final String issueDate;
  final String dueDate;
  final List<InvoiceItemModel> items;
  final double subtotal;
  final double tax;
  final double totalAmount;
  final double paidAmount;
  final String status;
  final String? notes;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.patientId,
    required this.patientName,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    this.notes,
  });

  double get balanceDue => totalAmount - paidAmount;
  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List? ?? [];
    List<InvoiceItemModel> itemList = rawItems
        .map((i) => InvoiceItemModel.fromJson(i))
        .toList();

    String patientName = json['patientName'] ?? '';
    if (patientName.isEmpty && json['patient'] is Map) {
      final p = json['patient'] as Map;
      final fName = p['first_name'] ?? p['firstName'] ?? '';
      final lName = p['last_name'] ?? p['lastName'] ?? '';
      patientName = '$fName $lName'.trim();
    }
    if (patientName.isEmpty) {
      patientName = 'Patient #${json['patient_id'] ?? json['patientId'] ?? ''}';
    }

    String statusStr = (json['status'] ?? 'Unpaid').toString();
    if (statusStr.isNotEmpty) {
      statusStr =
          statusStr[0].toUpperCase() + statusStr.substring(1).toLowerCase();
    }

    double totalAmount =
        double.tryParse(
          json['total_amount']?.toString() ??
              json['totalAmount']?.toString() ??
              '',
        ) ??
        0.0;
    double subtotal =
        double.tryParse(json['subtotal']?.toString() ?? '') ?? totalAmount;
    double paidAmount =
        double.tryParse(
          json['paid_amount']?.toString() ??
              json['paidAmount']?.toString() ??
              '',
        ) ??
        (statusStr == 'Paid' ? totalAmount : 0.0);

    String issueDate = json['issueDate'] ?? json['issue_date'] ?? '';
    if (issueDate.isEmpty && json['created_at'] != null) {
      issueDate = json['created_at'].toString().split('T')[0];
    }
    String dueDate = json['dueDate'] ?? json['due_date'] ?? issueDate;

    return InvoiceModel(
      id: (json['id'] ?? '').toString(),
      invoiceNumber: json['invoice_number'] ?? json['invoiceNumber'] ?? '',
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      patientName: patientName,
      issueDate: issueDate,
      dueDate: dueDate,
      items: itemList,
      subtotal: subtotal,
      tax: double.tryParse(json['tax']?.toString() ?? '') ?? 0.0,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      status: statusStr,
      notes: json['notes'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'patientId': patientId,
      'patientName': patientName,
      'issueDate': issueDate,
      'dueDate': dueDate,
      'items': items.map((i) => i.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'status': status,
      'notes': notes,
    };
  }
}
