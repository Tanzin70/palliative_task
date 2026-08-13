import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Controllers/invoice_provider.dart';
import '../../models/invoice_model.dart';
import 'create_invoice_screen.dart';
import 'invoice_detail_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({Key? key}) : super(key: key);
  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<InvoiceViewModel>(context, listen: false);
      if (vm.invoices.isEmpty) {
        vm.fetchInvoices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final invoiceVM = Provider.of<InvoiceViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
              );
            },
          ),
        ],
      ),
      body: invoiceVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : invoiceVM.invoices.isEmpty
          ? const Center(child: Text('No invoices recorded'))
          : RefreshIndicator(
              onRefresh: () => invoiceVM.fetchInvoices(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: invoiceVM.invoices.length,
                itemBuilder: (context, index) {
                  final invoice = invoiceVM.invoices[index];
                  return _buildInvoiceCard(context, invoice);
                },
              ),
            ),
    );
  }

  Widget _buildInvoiceCard(BuildContext context, InvoiceModel invoice) {
    Color statusColor = Colors.green;
    if (invoice.status == 'Unpaid') statusColor = Colors.orange;
    if (invoice.status == 'Partial') statusColor = Colors.blue;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              invoice.invoiceNumber,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '\$${invoice.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('Patient: ${invoice.patientName}'),
            Text(
              'Due Date: ${invoice.dueDate}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    invoice.status,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: statusColor.withOpacity(0.15),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  'Balance Due: \$${invoice.balanceDue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InvoiceDetailScreen(invoice: invoice),
            ),
          );
        },
      ),
    );
  }
}
