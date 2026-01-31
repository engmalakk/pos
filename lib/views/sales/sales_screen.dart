import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:pos_app/services/database/db_helper.dart';
import '../../l10n/app_localizations.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> filteredProducts = [];
  List<Map<String, dynamic>> allCustomers = [];
  Map<String, dynamic>? selectedCustomer;

  Map<int, Map<String, dynamic>> cart = {};
  double totalAmount = 0.0;
  final TextEditingController searchCtrl = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => isLoading = true);
    final db = await initDatabase();

    try {
      final p = await db.query('products');
      List<Map<String, dynamic>> c = await db.query('customers');

      if (c.isEmpty) {
        await db.insert('customers', {
          'name': 'Walk-in Customer',
          'phone': '000-000-0000',
        });
        c = await db.query('customers');
      }

      setState(() {
        allProducts = p;
        filteredProducts = List.from(p);
        allCustomers = c;
        if (c.isNotEmpty) {
          selectedCustomer = c.first;
        }
      });
    } catch (e) {
      print('Error loading data: $e');
      _showMessage('Error loading data: $e', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredProducts = List.from(allProducts);
      } else {
        filteredProducts = allProducts
            .where((p) => p['name']
                .toString()
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _addToCart(Map<String, dynamic> product) {
    int id = product['id'];
    int availableStock = product['stock'] ?? 0;
    int currentInCart = cart[id]?['qty'] ?? 0;

    if (availableStock <= 0) {
      _showMessage('❌ ${product['name']} is out of stock!', isError: true);
      return;
    }

    if (currentInCart >= availableStock) {
      _showMessage('❌ Maximum quantity reached. Available: $availableStock',
          isError: true);
      return;
    }

    setState(() {
      if (cart.containsKey(id)) {
        cart[id]!['qty']++;
      } else {
        cart[id] = {
          'id': id,
          'name': product['name'],
          'price': product['price'],
          'qty': 1,
          'stock': availableStock,
        };
      }
      _calculateTotal();
    });

    _showMessage('✅ Added ${product['name']} to cart');
  }

  void _removeFromCart(int productId) {
    if (!cart.containsKey(productId)) return;

    setState(() {
      if (cart[productId]!['qty'] > 1) {
        cart[productId]!['qty']--;
      } else {
        cart.remove(productId);
      }
      _calculateTotal();
    });
  }

  void _removeItemFromCart(int productId) {
    if (!cart.containsKey(productId)) return;

    setState(() {
      cart.remove(productId);
      _calculateTotal();
    });

    _showMessage('🗑️ Item removed from cart');
  }

  void _calculateTotal() {
    totalAmount = 0;
    cart.forEach((k, v) => totalAmount += (v['price'] * v['qty']));
  }

  void _showMessage(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _completeSale() async {
    if (selectedCustomer == null) {
      _showMessage("❌ Please select a customer first!", isError: true);
      return;
    }
    if (cart.isEmpty) {
      _showMessage("❌ Cart is empty! Add products first.", isError: true);
      return;
    }

    final db = await initDatabase();
    String invoiceNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}';

    try {
      await db.transaction((txn) async {
        int invoiceId = await txn.insert('invoices', {
          'invoice_number': invoiceNumber,
          'customer_id': selectedCustomer!['id'],
          'customer_name': selectedCustomer!['name'],
          'total': totalAmount,
          'grand_total': totalAmount,
          'date': DateTime.now().toIso8601String(),
          'payment_method': 'cash',
          'status': 'completed',
        });

        for (var item in cart.values) {
          await txn.insert('invoice_items', {
            'invoice_id': invoiceId,
            'product_id': item['id'],
            'product_name': item['name'],
            'quantity': item['qty'],
            'price': item['price'],
            'total': item['price'] * item['qty'],
          });

          await txn.rawUpdate(
              'UPDATE products SET stock = stock - ? WHERE id = ?',
              [item['qty'], item['id']]);
        }

        await _generateAndPrintInvoice(invoiceId, invoiceNumber);
      });

      setState(() {
        cart.clear();
        totalAmount = 0;
        searchCtrl.clear();
      });

      await _loadInitialData();
      _showMessage(
          "🎉 Sale Completed Successfully!\nInvoice: $invoiceNumber\nPDF generated for printing.");
    } catch (e) {
      _showMessage("❌ Error saving invoice: $e", isError: true);
    }
  }

  Future<void> _generateAndPrintInvoice(
      int invoiceId, String invoiceNumber) async {
    final db = await initDatabase();

    final invoiceResult = await db.query(
      'invoices',
      where: 'id = ?',
      whereArgs: [invoiceId],
    );

    final itemsResult = await db.query(
      'invoice_items',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
      orderBy: 'id ASC',
    );

    if (invoiceResult.isEmpty) return;

    final invoice = invoiceResult.first;
    final items = itemsResult;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'POS INVOICE',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Point of Sale System',
                style: pw.TextStyle(
                  fontSize: 14,
                ),
              ),
              pw.Text(
                'Phone: +966 50 123 4567',
                style: pw.TextStyle(
                  fontSize: 10,
                ),
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Invoice #: $invoiceNumber',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    DateTime.now().toString().substring(0, 19),
                    style: pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Customer: ${invoice['customer_name']}',
                    style: pw.TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Item',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Qty',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Price',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Total',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 5),
              ...items.map((item) => pw.Column(
                    children: [
                      pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              item['product_name'].toString(),
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              maxLines: 2,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              item['quantity'].toString(),
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              '\$${(item['price'] as double).toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              '\$${(item['total'] as double).toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 3),
                    ],
                  )),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL:',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '\$${(invoice['grand_total'] as double).toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Payment Method: Cash',
                style: pw.TextStyle(
                  fontSize: 10,
                ),
              ),
              pw.Text(
                'Status: Completed',
                style: pw.TextStyle(
                  fontSize: 10,
                ),
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Text(
                'Thank you for your purchase!',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Please come again',
                style: pw.TextStyle(
                  fontSize: 8,
                ),
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Invoice_$invoiceNumber.pdf',
      format: PdfPageFormat.roll80,
    );
  }

  Future<void> _printCurrentCart() async {
    if (cart.isEmpty) {
      _showMessage("❌ Cart is empty!", isError: true);
      return;
    }

    if (selectedCustomer == null) {
      _showMessage("❌ Please select a customer first!", isError: true);
      return;
    }

    final pdf = pw.Document();
    final invoiceNumber = 'TEMP-${DateTime.now().millisecondsSinceEpoch}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'QUOTATION',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Point of Sale System',
                style: pw.TextStyle(
                  fontSize: 14,
                ),
              ),
              pw.Text(
                'Phone: +966 50 123 4567',
                style: pw.TextStyle(
                  fontSize: 10,
                ),
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Quote #: $invoiceNumber',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    DateTime.now().toString().substring(0, 19),
                    style: pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Customer: ${selectedCustomer!['name']}',
                    style: pw.TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Item',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Qty',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Price',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      'Total',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 5),
              ...cart.values.map((item) => pw.Column(
                    children: [
                      pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              item['name'].toString(),
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              maxLines: 2,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              item['qty'].toString(),
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              '\$${(item['price'] as double).toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              '\$${((item['price'] as double) * item['qty']).toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 3),
                    ],
                  )),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL:',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '\$${totalAmount.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Text(
                'This is a quotation, not an invoice',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
              pw.Text(
                'Thank you for your business!',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Quotation_$invoiceNumber.pdf',
      format: PdfPageFormat.roll80,
    );
  }

  void _clearCart() {
    if (cart.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('Clear Cart', style: TextStyle(color: Colors.white)),
        content: const Text('Remove all items from cart?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                cart.clear();
                totalAmount = 0;
              });
              _showMessage('Cart cleared');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _selectCustomer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Customer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: allCustomers.length,
                itemBuilder: (context, index) {
                  final customer = allCustomers[index];
                  return ListTile(
                    leading: const Icon(Icons.person, color: Colors.blueAccent),
                    title: Text(
                      customer['name'],
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: customer['phone'] != null
                        ? Text(
                            customer['phone'].toString(),
                            style: const TextStyle(color: Colors.white70),
                          )
                        : null,
                    trailing: selectedCustomer?['id'] == customer['id']
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () {
                      setState(() => selectedCustomer = customer);
                      Navigator.pop(context);
                      _showMessage('✅ Selected customer: ${customer['name']}');
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addNewCustomer,
                icon: const Icon(Icons.person_add),
                label: const Text('Add New Customer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addNewCustomer() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('Add New Customer',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone (Optional)',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) {
                _showMessage('❌ Please enter customer name', isError: true);
                return;
              }

              final db = await initDatabase();
              await db.insert('customers', {
                'name': nameController.text.trim(),
                'phone': phoneController.text.trim(),
              });

              Navigator.pop(context);
              await _loadInitialData();
              _showMessage('✅ Customer added successfully');
            },
            child: const Text('Save Customer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 900;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        title: Text(
          l10n.posTerminal,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        elevation: 4,
        actions: [
          if (cart.isNotEmpty)
            IconButton(
              tooltip: l10n.printReceipt,
              onPressed: _printCurrentCart,
              icon: const Icon(Icons.print, color: Colors.white),
            ),
          const SizedBox(width: 10),
        ],
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.deepPurple),
                  const SizedBox(height: 20),
                  Text(
                    l10n.loading,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          : isSmallScreen
              ? _buildSmallScreenLayout()
              : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1D2136),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0E21),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: _filterProducts,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "🔍 Search products...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      suffixIcon: searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: Colors.white70),
                              onPressed: () {
                                searchCtrl.clear();
                                _filterProducts('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: _selectCustomer,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0E21),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedCustomer == null
                            ? Colors.redAccent
                            : Colors.blueAccent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          color: Colors.blueAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selectedCustomer?['name'] ?? 'Select Customer',
                            style: TextStyle(
                              color: selectedCustomer == null
                                  ? Colors.redAccent
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.blueAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildProductsSection(),
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.30,
                constraints: const BoxConstraints(
                  minWidth: 320,
                  maxWidth: 450,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF131930),
                  border: Border(left: BorderSide(color: Colors.white24)),
                ),
                child: _buildCartSection(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallScreenLayout() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1D2136),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E21),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: searchCtrl,
                  onChanged: _filterProducts,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "🔍 Search products...",
                    hintStyle: const TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    suffixIcon: searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon:
                                const Icon(Icons.clear, color: Colors.white70),
                            onPressed: () {
                              searchCtrl.clear();
                              _filterProducts('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _selectCustomer,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0E21),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedCustomer == null
                          ? Colors.redAccent
                          : Colors.blueAccent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        color: Colors.blueAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          selectedCustomer?['name'] ?? 'Select Customer',
                          style: TextStyle(
                            color: selectedCustomer == null
                                ? Colors.redAccent
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.blueAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Cart summary (small screen)
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF131930),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "🛒 Cart: ${cart.length} items",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Total: \$${totalAmount.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                onPressed: () => _showCartModal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text("View Cart"),
              ),
            ],
          ),
        ),

        // Products section
        Expanded(
          child: _buildProductsSection(),
        ),
      ],
    );
  }

  void _showCartModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 20),

              // Cart header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "🛒 Shopping Cart",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Cart items
              Expanded(
                child: cart.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_cart_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "Your cart is empty",
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: cart.length,
                        itemBuilder: (context, index) {
                          final key = cart.keys.elementAt(index);
                          final item = cart[key]!;
                          final subtotal = item['qty'] * item['price'];

                          return Card(
                            color: const Color(0xFF1D2136),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    Colors.blueAccent.withOpacity(0.2),
                                child: Text(
                                  item['qty'].toString(),
                                  style: const TextStyle(
                                    color: Colors.blueAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                item['name'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "\$${item['price']} each",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18),
                                    color: Colors.amber,
                                    onPressed: () =>
                                        _removeFromCart(item['id']),
                                  ),
                                  Text(
                                    "×${item['qty']}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18),
                                    color: Colors.blueAccent,
                                    onPressed: () => _addToCart({
                                      'id': item['id'],
                                      'name': item['name'],
                                      'price': item['price'],
                                      'stock': item['stock'],
                                    }),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "\$${subtotal.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Colors.greenAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18),
                                    color: Colors.redAccent,
                                    onPressed: () =>
                                        _removeItemFromCart(item['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Cart summary and actions
              Container(
                padding: const EdgeInsets.all(20),
                color: const Color(0xFF1D2136),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "TOTAL",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$${totalAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.clear_all, size: 20),
                            label: const Text("Clear Cart"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: cart.isEmpty ? null : _clearCart,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle, size: 20),
                            label: const Text(
                              "Complete Sale",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  cart.isEmpty || selectedCustomer == null
                                      ? Colors.grey
                                      : Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: cart.isEmpty || selectedCustomer == null
                                ? null
                                : () {
                                    Navigator.pop(context);
                                    _completeSale();
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsSection() {
    return Column(
      children: [
        // Products header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1D2136),
            border: const Border(bottom: BorderSide(color: Colors.white24)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "🛍️ Products (${filteredProducts.length})",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (searchCtrl.text.isNotEmpty)
                TextButton(
                  onPressed: () {
                    searchCtrl.clear();
                    _filterProducts('');
                  },
                  child: const Text(
                    'Clear Search',
                    style: TextStyle(color: Colors.blueAccent),
                  ),
                ),
            ],
          ),
        ),

        // Products grid
        if (filteredProducts.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    searchCtrl.text.isEmpty
                        ? Icons.inventory_outlined
                        : Icons.search_off,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    searchCtrl.text.isEmpty
                        ? 'No products available'
                        : 'No products found for "${searchCtrl.text}"',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 1200
                    ? 4
                    : MediaQuery.of(context).size.width > 800
                        ? 3
                        : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) =>
                  _buildProductCard(filteredProducts[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    int stock = product['stock'] ?? 0;
    bool isOutOfStock = stock <= 0;
    int inCart = cart[product['id']]?['qty'] ?? 0;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      color: isOutOfStock ? const Color(0xFF2A2A2A) : const Color(0xFF1D2136),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: isOutOfStock ? null : () => _addToCart(product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isOutOfStock
                          ? Colors.grey.withOpacity(0.3)
                          : Colors.blueAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.shopping_bag,
                      size: 32,
                      color: isOutOfStock ? Colors.grey : Colors.blueAccent,
                    ),
                  ),
                  if (inCart > 0)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Text(
                        inCart.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                product['name'].toString(),
                style: TextStyle(
                  color: isOutOfStock ? Colors.grey : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                "\$${product['price']}",
                style: TextStyle(
                  color: isOutOfStock ? Colors.grey : Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isOutOfStock
                      ? Colors.red.withOpacity(0.2)
                      : Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  "Stock: $stock",
                  style: TextStyle(
                    color: isOutOfStock ? Colors.redAccent : Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(
                    isOutOfStock ? Icons.block : Icons.add_shopping_cart,
                    size: 16,
                  ),
                  label: Text(isOutOfStock ? "Out of Stock" : "Add to Cart"),
                  onPressed: isOutOfStock ? null : () => _addToCart(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isOutOfStock ? Colors.grey : Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartSection() {
    return Column(
      children: [
        // Cart header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.2),
            border: const Border(bottom: BorderSide(color: Colors.white24)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "🛒 Shopping Cart",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${cart.length} items",
                  style: const TextStyle(
                    color: Colors.blueAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Cart items list
        Expanded(
          child: cart.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Your cart is empty",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Add products from the left panel",
                        style: TextStyle(
                            color: Colors.blueAccent.withOpacity(0.7)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.length,
                  itemBuilder: (context, index) {
                    final key = cart.keys.elementAt(index);
                    final item = cart[key]!;
                    final subtotal = item['qty'] * item['price'];

                    return Card(
                      color: const Color(0xFF1D2136),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueAccent.withOpacity(0.2),
                          child: Text(
                            item['qty'].toString(),
                            style: const TextStyle(
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          item['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          "\$${item['price']} each",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              color: Colors.amber,
                              onPressed: () => _removeFromCart(item['id']),
                            ),
                            Text(
                              "×${item['qty']}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              color: Colors.blueAccent,
                              onPressed: () => _addToCart({
                                'id': item['id'],
                                'name': item['name'],
                                'price': item['price'],
                                'stock': item['stock'],
                              }),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "\$${subtotal.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: Colors.redAccent,
                              onPressed: () => _removeItemFromCart(item['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Cart summary and actions
        Container(
          padding: const EdgeInsets.all(20),
          color: const Color(0xFF1D2136),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "TOTAL",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "\$${totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Customer info
              if (selectedCustomer != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person,
                        color: Colors.green,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCustomer!['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (selectedCustomer!['phone'] != null &&
                                selectedCustomer!['phone']
                                    .toString()
                                    .isNotEmpty)
                              Text(
                                selectedCustomer!['phone'].toString(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.clear_all, size: 20),
                      label: const Text("Clear Cart"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: cart.isEmpty ? null : _clearCart,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle, size: 20),
                      label: const Text(
                        "Complete Sale",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            cart.isEmpty || selectedCustomer == null
                                ? Colors.grey
                                : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: cart.isEmpty || selectedCustomer == null
                          ? null
                          : _completeSale,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
