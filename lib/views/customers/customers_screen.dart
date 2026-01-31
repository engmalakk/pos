import 'package:flutter/material.dart';
import 'package:pos_app/services/database/db_helper.dart';
import '../../l10n/app_localizations.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Map<String, dynamic>> customers = [];
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  int? editingId;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final db = await initDatabase();
    final res = await db.query('customers', orderBy: 'id DESC');
    setState(() => customers = res);
  }

  Future<void> saveCustomer() async {
    if (nameCtrl.text.isEmpty) return;
    final db = await initDatabase();
    final data = {'name': nameCtrl.text, 'phone': phoneCtrl.text};

    if (editingId == null) {
      await db.insert('customers', data);
    } else {
      await db.update('customers', data, where: 'id=?', whereArgs: [editingId]);
    }
    Navigator.pop(context);
    loadCustomers();
  }

  Future<void> deleteCustomer(int customerId, String customerName) async {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('🗑️ Delete Customer',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "$customerName"?\n\nThis action cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final db = await initDatabase();

              try {
                final linked = await db.query(
                  'invoices',
                  where: 'customer_id=?',
                  whereArgs: [customerId],
                );

                if (linked.isNotEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('❌ Cannot delete customer linked to invoices'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                  return;
                }

                await db.delete('customers',
                    where: 'id=?', whereArgs: [customerId]);

                loadCustomers();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ "$customerName" deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
          title: const Text("CUSTOMERS"), backgroundColor: Colors.transparent),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.person_add),
        onPressed: () => showCustomerDialog(),
      ),
      body: ListView.builder(
        itemCount: customers.length,
        itemBuilder: (context, i) {
          final c = customers[i];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            decoration: BoxDecoration(
                color: const Color(0xFF1D2136),
                borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              title: Text(c['name'],
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(c['phone'] ?? "No Phone",
                  style: const TextStyle(color: Colors.grey)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueAccent),
                    onPressed: () => showCustomerDialog(customer: c),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () {
                      if (mounted) {
                        deleteCustomer(c['id'], c['name']);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void showCustomerDialog({Map<String, dynamic>? customer}) {
    if (customer != null) {
      nameCtrl.text = customer['name'];
      phoneCtrl.text = customer['phone'] ?? "";
      editingId = customer['id'];
    } else {
      nameCtrl.clear();
      phoneCtrl.clear();
      editingId = null;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1D2136),
        title: Text(editingId == null ? "Add Customer" : "Edit"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: "Phone")),
          ],
        ),
        actions: [
          ElevatedButton(onPressed: saveCustomer, child: const Text("Save"))
        ],
      ),
    );
  }
}
