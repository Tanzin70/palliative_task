import 'package:flutter/material.dart';
import 'package:palliative_task/views/record_payment_screen.dart';
import '../../models/invoice_model.dart';
import 'package:provider/provider.dart';
import '../Controllers/invoice_provider.dart';

class InvoiceDetailScreen extends StatelessWidget {
  final InvoiceModel invoice;
  const InvoiceDetailScreen({Key? key, required this.invoice})
    : super(key: key);
  @override
  Widget build(BuildContext context) {
    final invoice = context.watch<InvoiceViewModel>().invoices.firstWhere(
      (e) => e.id == this.invoice.id,
      orElse: () => this.invoice,
    );
    return Scaffold(
      appBar: AppBar(title: Text(invoice.invoiceNumber)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          label: Text(
                            invoice.status,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          backgroundColor: invoice.status == 'Paid'
                              ? Colors.green
                              : invoice.status == 'Partial'
                              ? Colors.blue
                              : Colors.orange,
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    _row('Patient Name:', invoice.patientName),
                    _row('Issue Date:', invoice.issueDate),
                    _row('Due Date:', invoice.dueDate),
                    _row(
                      'Total Amount:',
                      '\$${invoice.totalAmount.toStringAsFixed(2)}',
                    ),
                    _row(
                      'Paid Amount:',
                      '\$${invoice.paidAmount.toStringAsFixed(2)}',
                    ),
                    _row(
                      'Balance Due:',
                      '\$${invoice.balanceDue.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payment_rounded),
                label: const Text(
                  'Record Payment',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecordPaymentScreen(invoice: invoice),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
