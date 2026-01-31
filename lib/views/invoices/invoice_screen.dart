import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pos_app/services/database/db_helper.dart';
import '../../l10n/app_localizations.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  List<Map<String, dynamic>> invoices = [];

  @override
  void initState() {
    super.initState();
    loadInvoices();
  }

  Future<void> loadInvoices() async {
    final db = await initDatabase();
    invoices = await db.query('invoices', orderBy: 'date DESC');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(l10n.invoices),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: invoices.isEmpty
            ? Center(
                child: Text(
                  'No invoices available',
                  style: const TextStyle(color: Colors.white70, fontSize: 18),
                ),
              )
            : ListView.builder(
                itemCount: invoices.length,
                itemBuilder: (_, i) {
                  final inv = invoices[i];
                  return Card(
                    color: const Color(0xFF1E1E2C),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      title: Text('Invoice #${inv['id']}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'Customer: ${inv['customer_name']} | Total: \$${inv['total']}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Text(inv['date'], style: const TextStyle(color: Colors.white54)),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
