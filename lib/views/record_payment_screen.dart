import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/invoice_model.dart';
import '../Controllers/payment_provider.dart';
import '../Controllers/invoice_provider.dart';

class RecordPaymentScreen extends StatefulWidget {
  final InvoiceModel invoice;
  const RecordPaymentScreen({Key? key, required this.invoice})
    : super(key: key);
  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _dateController;
  late TextEditingController _notesController;
  String _paymentMethod = 'Insurance';
  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.invoice.balanceDue.toStringAsFixed(2),
    );
    _dateController = TextEditingController(
      text: DateTime.now().toString().split(' ')[0],
    );
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitPayment() async {
    if (_formKey.currentState!.validate()) {
      final payVM = Provider.of<PaymentViewModel>(context, listen: false);
      final invoiceVM = Provider.of<InvoiceViewModel>(context, listen: false);
      final amt = double.parse(_amountController.text.trim());
      final ok = await payVM.recordPayment(
        invoiceId: widget.invoice.id,
        amount: amt,
        paymentMethod: _paymentMethod,
        paymentDate: _dateController.text.trim(),
        notes: _notesController.text.trim(),
      );
      if (ok && mounted) {
        final newStatus =
            (amt + widget.invoice.paidAmount) >= widget.invoice.totalAmount
            ? 'Paid'
            : 'Partial';
        invoiceVM.updateInvoiceLocally(widget.invoice.id, amt, newStatus);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment recorded successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final payVM = Provider.of<PaymentViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment for ${widget.invoice.invoiceNumber}'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Patient: ${widget.invoice.patientName}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Remaining Balance Due: \$${widget.invoice.balanceDue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Payment Amount (\$)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty)
                    return 'Please enter payment amount';
                  final num = double.tryParse(v);
                  if (num == null || num <= 0)
                    return 'Enter a valid positive amount';
                  if (num > widget.invoice.balanceDue)
                    return 'Amount exceeds remaining balance';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  border: OutlineInputBorder(),
                ),
                items: ['Cash', 'Card', 'Bank Transfer', 'Insurance']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Payment Date',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Transaction Notes / Auth Code',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: payVM.isLoading ? null : _submitPayment,
                  child: payVM.isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Confirm Payment Record',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
