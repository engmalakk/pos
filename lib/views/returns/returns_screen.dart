import 'package:flutter/material.dart';
import 'package:pos_app/services/database/db_helper.dart';

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  List<Map<String, dynamic>> invoices = [];
  Map<int, Map<int, int>> returnQuantities = {}; 
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadInvoices();
  }

  Future<void> loadInvoices({String? query}) async {
    final db = await initDatabase();
    if (query != null && query.isNotEmpty) {
      invoices = await db.query('invoices', where: 'id = ?', whereArgs: [query]);
    } else {
      invoices = await db.query('invoices', orderBy: 'date DESC', limit: 20);
    }
    setState(() {});
  }

  Future<List<Map<String, dynamic>>> loadInvoiceItems(int invoiceId) async {
    final db = await initDatabase();
   
    return await db.rawQuery('''
      SELECT ii.*, p.name as product_name 
      FROM invoice_items ii
      JOIN products p ON ii.product_id = p.id
      WHERE ii.invoice_id = ?
    ''', [invoiceId]);
  }

  Future<void> processReturn(int invoiceId, Map<int, int> itemsToReturn, List<Map<String, dynamic>> originalItems) async {
    if (itemsToReturn.isEmpty || itemsToReturn.values.every((v) => v == 0)) {
      _showMsg("Please enter return quantities", isError: true);
      return;
    }

    final db = await initDatabase();
    final batch = db.batch();

    for (var entry in itemsToReturn.entries) {
      final productId = entry.key;
      final qtyToReturn = entry.value;

     
      final originalItem = originalItems.firstWhere((i) => i['product_id'] == productId);
      final int purchasedQty = originalItem['quantity'];

      if (qtyToReturn > purchasedQty) {
        _showMsg("Cannot return more than purchased ($purchasedQty) for ${originalItem['product_name']}", isError: true);
        return; 
      }

      if (qtyToReturn <= 0) continue;

    
      batch.rawUpdate(
        'UPDATE products SET stock = stock + ? WHERE id = ?',
        [qtyToReturn, productId]
      );

   
      batch.insert('returns', {
        'invoice_id': invoiceId,
        'product_id': productId,
        'quantity': qtyToReturn,
        'date': DateTime.now().toIso8601String(),
      });
    }

    await batch.commit();
    _showMsg("Return Processed & Stock Updated Successfully");
    
    setState(() {
      returnQuantities[invoiceId] = {};
    });
    loadInvoices();
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(title: const Text("SALES RETURNS"), backgroundColor: Colors.transparent),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(child: _buildInvoiceList()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: TextField(
        controller: _searchCtrl,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search Invoice ID...",
          prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
          filled: true, fillColor: const Color(0xFF1D2136),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
        onChanged: (v) => loadInvoices(query: v),
      ),
    );
  }

  Widget _buildInvoiceList() {
    if (invoices.isEmpty) return const Center(child: Text("No Invoices Found", style: TextStyle(color: Colors.grey)));
    
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: invoices.length,
      itemBuilder: (_, i) {
        final inv = invoices[i];
        return Card(
          color: const Color(0xFF1D2136),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ExpansionTile(
            iconColor: Colors.blueAccent,
            title: Text("Invoice #${inv['id']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text("Date: ${inv['date'].toString().substring(0, 10)} | Total: \$${inv['total']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
            children: [
              FutureBuilder<List<Map<String, dynamic>>>(
                future: loadInvoiceItems(inv['id']),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  final items = snapshot.data!;
                  return Column(
                    children: [
                      ...items.map((item) => _buildItemReturnRow(inv['id'], item)),
                      _buildProcessButton(inv['id'], items),
                    ],
                  );
                },
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemReturnRow(int invId, Map<String, dynamic> item) {
    return ListTile(
      title: Text(item['product_name'], style: const TextStyle(color: Colors.white)),
      subtitle: Text("Purchased: ${item['quantity']}", style: const TextStyle(color: Colors.white60)),
      trailing: SizedBox(
        width: 80,
        child: TextField(
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: "Return", hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.5))),
          ),
          onChanged: (v) {
            int val = int.tryParse(v) ?? 0;
            returnQuantities[invId] ??= {};
            returnQuantities[invId]![item['product_id']] = val;
          },
        ),
      ),
    );
  }

  Widget _buildProcessButton(int invId, List<Map<String, dynamic>> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.assignment_return),
        label: const Text("Process Selected Returns"),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        onPressed: () => processReturn(invId, returnQuantities[invId] ?? {}, items),
      ),
    );
  }
}