import 'package:flutter/material.dart';
import 'package:pos_app/services/database/db_helper.dart';

class WarehousesScreen extends StatefulWidget {
  const WarehousesScreen({super.key});

  @override
  State<WarehousesScreen> createState() => _WarehousesScreenState();
}

class _WarehousesScreenState extends State<WarehousesScreen> {
  List<Map<String, dynamic>> warehouses = [];
  final TextEditingController nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadWarehouses();
  }

  Future<void> loadWarehouses() async {
    final db = await initDatabase();
    warehouses = await db.query('warehouses');
    setState(() {});
  }

  Future<void> addOrUpdateWarehouse({int? id}) async {
    final text = nameCtrl.text.trim();
    if (text.isEmpty) return;

    final db = await initDatabase();

    if (id == null) {
    
      await db.insert('warehouses', {'name': text});
    } else {
    
      await db.update('warehouses', {'name': text}, where: 'id=?', whereArgs: [id]);
    }

    nameCtrl.clear();
    Navigator.pop(context);
    loadWarehouses();
  }

  Future<void> deleteWarehouse(int id) async {
    final db = await initDatabase();

    
    final products = await db.query('products', where: 'warehouse_id=?', whereArgs: [id]);
    if (products.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot delete warehouse with products!'), backgroundColor: Colors.red),
      );
      return;
    }

    await db.delete('warehouses', where: 'id=?', whereArgs: [id]);
    loadWarehouses();
  }

  void showAddOrEditDialog({int? id, String? currentName}) {
    if (currentName != null) nameCtrl.text = currentName;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C1F26),
        title: Text(id == null ? 'Add Warehouse' : 'Edit Warehouse', style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Warehouse name',
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white30),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () {
                nameCtrl.clear();
                Navigator.pop(context);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            onPressed: () => addOrUpdateWarehouse(id: id),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Warehouses'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: () => showAddOrEditDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Warehouse'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: warehouses.length,
                itemBuilder: (_, i) {
                  final w = warehouses[i];
                  return Card(
                    color: const Color(0xFF1C1F26),
                    child: ListTile(
                      title: Text(w['name'], style: const TextStyle(color: Colors.white)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.amber),
                            onPressed: () => showAddOrEditDialog(id: w['id'], currentName: w['name']),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteWarehouse(w['id']),
                          ),
                        ],
                      ),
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
}
