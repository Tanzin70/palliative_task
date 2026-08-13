import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Controllers/invoice_provider.dart';
import '../Controllers/patient_provider.dart';

class LineItemInput {
  TextEditingController description = TextEditingController();
  TextEditingController quantity = TextEditingController();
  TextEditingController unitPrice = TextEditingController();
}

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({Key? key}) : super(key: key);
  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPatientId;
  final TextEditingController _dueDateController = TextEditingController(
    text: DateTime.now().add(const Duration(days: 14)).toString().split(' ')[0],
  );
  final TextEditingController _notesController = TextEditingController();
  List<LineItemInput> lineItems = [
    LineItemInput()..description.text = 'Palliative Care Consultation',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PatientViewModel>(context, listen: false).fetchPatients();
    });
  }

  @override
  void dispose() {
    _dueDateController.dispose();
    _notesController.dispose();
    for (var item in lineItems) {
      item.description.dispose();
      item.quantity.dispose();
      item.unitPrice.dispose();
    }
    super.dispose();
  }

  double get _calculatedTotal {
    double total = 0.0;
    for (var item in lineItems) {
      final q = double.tryParse(item.quantity.text) ?? 0.0;
      final p = double.tryParse(item.unitPrice.text) ?? 0.0;
      total += (q * p);
    }
    return total;
  }

  void _submitInvoice() async {
    if (_selectedPatientId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a patient')));
      return;
    }
    if (_formKey.currentState!.validate()) {
      final items = lineItems.map((i) {
        final qty = int.tryParse(i.quantity.text.trim()) ?? 1;
        final price = double.tryParse(i.unitPrice.text.trim()) ?? 0.0;
        return {
          "item_name": i.description.text.trim(),
          "quantity": qty,
          "unit_price": price,
        };
      }).toList();
      final patIdInt = int.tryParse(_selectedPatientId!) ?? _selectedPatientId;
      final invoiceVM = Provider.of<InvoiceViewModel>(context, listen: false);
      final ok = await invoiceVM.createInvoice({
        'patient_id': patIdInt,
        'due_date': _dueDateController.text.trim(),
        'items': items,
        if (_notesController.text.trim().isNotEmpty)
          'notes': _notesController.text.trim(),
      });
      if (mounted) {
        if (ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice created successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (invoiceVM.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(invoiceVM.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final patientVM = Provider.of<PatientViewModel>(context);
    final invoiceVM = Provider.of<InvoiceViewModel>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Invoice')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Patient Dropdown
              DropdownButtonFormField<String>(
                value: _selectedPatientId,
                decoration: const InputDecoration(
                  labelText: 'Select Patient *',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                items: patientVM.patients.map((p) {
                  return DropdownMenuItem(
                    value: p.id,
                    child: Text('${p.fullName} (${p.id})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedPatientId = val;
                  });
                },
                validator: (v) => v == null ? 'Please select a patient' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dueDateController,
                decoration: const InputDecoration(
                  labelText: 'Due Date *',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Invoice Line Items',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Item'),
                    onPressed: () {
                      setState(() {
                        lineItems.add(LineItemInput());
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...lineItems.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: item.description,
                                decoration: InputDecoration(
                                  labelText: 'Service Item #${idx + 1}',
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                            if (lineItems.length > 1)
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    lineItems.removeAt(idx);
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: item.quantity,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Qty',
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: item.unitPrice,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Unit Price (\$)',
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 52,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '\$${((double.tryParse(item.quantity.text) ?? 0) * (double.tryParse(item.unitPrice.text) ?? 0)).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
              Card(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Amount:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${_calculatedTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Payment Notes / Terms',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: invoiceVM.isLoading ? null : _submitInvoice,
                  child: invoiceVM.isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Generate Invoice',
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
