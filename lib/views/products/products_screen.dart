import 'package:flutter/material.dart';
import 'package:pos_app/services/database/db_helper.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> warehouses = [];
  
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController stockCtrl = TextEditingController();
  
  int? selectedWarehouse;
  int? editingProductId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      final db = await initDatabase();

      warehouses = await db.query('warehouses');
      
     
      final productsResult = await db.rawQuery('''
        SELECT p.*, w.name as warehouse_name
        FROM products p
        LEFT JOIN warehouses w ON p.warehouse_id = w.id
        ORDER BY p.name ASC
      ''');
      
      setState(() => products = productsResult);
    } catch (e) {
      _showMessage('Error loading data: $e', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveProduct() async {
    final name = nameCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text) ?? 0;
    final stock = int.tryParse(stockCtrl.text) ?? 0;

    if (name.isEmpty) {
      _showMessage('❌ Please enter product name', isError: true);
      return;
    }

    if (price <= 0) {
      _showMessage('❌ Please enter a valid price', isError: true);
      return;
    }

    if (selectedWarehouse == null) {
      _showMessage('❌ Please select a warehouse', isError: true);
      return;
    }

    final db = await initDatabase();

    try {
      if (editingProductId == null) {
 
        await db.insert('products', {
          'name': name,
          'price': price,
          'stock': stock,
          'warehouse_id': selectedWarehouse,
        });
      } else {
     
        await db.update(
          'products',
          {
            'name': name,
            'price': price,
            'stock': stock,
            'warehouse_id': selectedWarehouse,
          },
          where: 'id=?',
          whereArgs: [editingProductId],
        );
      }

      _clearForm();
      if (mounted) {
        Navigator.pop(context);
      }
      await _loadData();
      
      if (mounted) {
        _showMessage(
          editingProductId == null 
              ? '✅ Product added successfully' 
              : '✅ Product updated successfully'
        );
      }
    } catch (e) {
      _showMessage('❌ Error: $e', isError: true);
    }
  }

  void _clearForm() {
    nameCtrl.clear();
    priceCtrl.clear();
    stockCtrl.clear();
    selectedWarehouse = null;
    editingProductId = null;
  }

  void _showProductDialog({Map<String, dynamic>? product}) {
    if (product != null) {
      nameCtrl.text = product['name'].toString();
      priceCtrl.text = product['price'].toString();
      stockCtrl.text = product['stock'].toString();
      selectedWarehouse = product['warehouse_id'];
      editingProductId = product['id'];
    } else {
      _clearForm();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          editingProductId == null ? '➕ Add Product' : '✏️ Edit Product',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.shopping_bag, color: Colors.deepPurple),
                  border: OutlineInputBorder(),
                ),
              ),
              
              const SizedBox(height: 15),
              
          
              TextField(
                controller: priceCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price (\$)',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.attach_money, color: Colors.green),
                  border: OutlineInputBorder(),
                ),
              ),
              
              const SizedBox(height: 15),
              
          
              TextField(
                controller: stockCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock Quantity',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.inventory, color: Colors.blue),
                  border: OutlineInputBorder(),
                ),
              ),
              
              const SizedBox(height: 15),
              
          
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E21),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white30),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedWarehouse,
                    hint: const Text(
                      'Select Warehouse',
                      style: TextStyle(color: Colors.white70),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1D2136),
                    style: const TextStyle(color: Colors.white),
                    items: warehouses.map((warehouse) {
                      return DropdownMenuItem<int>(
                        value: warehouse['id'],
                        child: Text(
                          warehouse['name'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedWarehouse = value);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _clearForm();
              Navigator.pop(context);
            },
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: _saveProduct,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(int productId, String productName) async {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('🗑️ Delete Product', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "$productName"?\n\nThis action cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              final db = await initDatabase();

              try {
           
                final linked = await db.query(
                  'invoice_items',
                  where: 'product_id=?',
                  whereArgs: [productId],
                );
                
                if (linked.isNotEmpty) {
                  if (mounted) {
                    _showMessage('❌ Cannot delete product linked to invoices', isError: true);
                  }
                  return;
                }

           
                await db.delete('products', where: 'id=?', whereArgs: [productId]);
                
           
                await _loadData();
                
                if (mounted) {
                  _showMessage('✅ "$productName" deleted successfully');
                }
              } catch (e) {
                if (mounted) {
                  _showMessage('❌ Error: $e', isError: true);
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

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('📦 Products', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () => _showProductDialog(),
        child: const Icon(Icons.add),
      ),
      
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            )
          : products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inventory_outlined, size: 100, color: Colors.grey),
                      const SizedBox(height: 20),
                      const Text(
                        'No Products Found',
                        style: TextStyle(color: Colors.grey, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Add your first product using the + button',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.4,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) => _buildProductCard(products[index]),
                  ),
                ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final stock = product['stock'] ?? 0;
    final price = product['price'] ?? 0;
    final warehouseName = product['warehouse_name'] ?? 'No Warehouse';
    
    Color stockColor;
    String stockStatus;
    
    if (stock <= 0) {
      stockColor = Colors.redAccent;
      stockStatus = 'Out of Stock';
    } else if (stock <= 10) {
      stockColor = Colors.orangeAccent;
      stockStatus = 'Low Stock';
    } else {
      stockColor = Colors.greenAccent;
      stockStatus = 'In Stock';
    }
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: const Color(0xFF1E1E2C),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
       
            Text(
              product['name'].toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 10),
            
     
            Row(
              children: [
                const Icon(Icons.attach_money, color: Colors.greenAccent, size: 16),
                const SizedBox(width: 5),
                Text(
                  price.toStringAsFixed(2),
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 10),
            
        
            Row(
              children: [
                const Icon(Icons.warehouse, color: Colors.blueAccent, size: 14),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    warehouseName,
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 10),
            
      
            Row(
              children: [
                const Icon(Icons.inventory, color: Colors.white70, size: 14),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock: $stock',
                        style: TextStyle(color: stockColor, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        stockStatus,
                        style: TextStyle(color: stockColor.withOpacity(0.7), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Spacer(),
            
       
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.edit, size: 14),
                    label: const Text('Edit', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.withOpacity(0.2),
                      foregroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      if (mounted) {
                        _showProductDialog(product: product);
                      }
                    },
                  ),
                ),
                
                const SizedBox(width: 8),
                
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.delete, size: 14),
                    label: const Text('Delete', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.2),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () async {
                      if (mounted) {
                        try {
                          await _deleteProduct(
                            product['id'],
                            product['name'].toString(),
                          );
                        } catch (e) {
                          if (mounted) {
                            _showMessage('❌ Error: $e', isError: true);
                          }
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}