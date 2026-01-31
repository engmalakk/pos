import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pos_app/services/database/db_helper.dart';

class AiInventoryScreen extends StatefulWidget {
  const AiInventoryScreen({super.key});

  @override
  State<AiInventoryScreen> createState() => _AiInventoryScreenState();
}

class _AiInventoryScreenState extends State<AiInventoryScreen> {
  List<Map<String, dynamic>> analysisData = [];
  bool isLoading = true;
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();
    runAiAnalysis();
  }

  
  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(settings);
  }


  Future<void> _sendNotification(String productName, double daysLeft) async {
    const AndroidNotificationDetails details = AndroidNotificationDetails(
      'stock_alerts', 'Stock Alerts',
      importance: Importance.max,
      priority: Priority.high,
      color: Colors.redAccent,
    );
    
    await _notificationsPlugin.show(
      productName.hashCode, 
      '⚠️ Inventory Alert: $productName',
      'Predicted to run out in ${daysLeft.toStringAsFixed(1)} days. Reorder now!',
      const NotificationDetails(android: details),
    );
  }

  
  Future<void> runAiAnalysis() async {
    setState(() => isLoading = true);
    final db = await initDatabase();

   
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT 
        p.id, p.name, p.stock,
        (SELECT SUM(quantity) FROM invoice_items WHERE product_id = p.id) as total_sold,
        (SELECT COUNT(DISTINCT date(date)) FROM invoices 
         JOIN invoice_items ON invoices.id = invoice_items.invoice_id 
         WHERE product_id = p.id) as sales_days
      FROM products p
    ''');

    List<Map<String, dynamic>> tempAnalysis = [];

    for (var row in result) {
      int stock = row['stock'] ?? 0;
      int totalSold = (row['total_sold'] as num?)?.toInt() ?? 0;
      int days = (row['sales_days'] as num?)?.toInt() ?? 1;
      if (days == 0) days = 1;

      double avgDailyVelocity = totalSold / days;
     
      double daysLeft = avgDailyVelocity > 0 ? stock / avgDailyVelocity : 999.0;

    
      if (daysLeft <= 3 && stock > 0) {
        _sendNotification(row['name'], daysLeft);
      }

      tempAnalysis.add({
        'name': row['name'],
        'stock': stock,
        'velocity': avgDailyVelocity,
        'daysLeft': daysLeft,
      });
    }

   
    tempAnalysis.sort((a, b) => a['daysLeft'].compareTo(b['daysLeft']));

    setState(() {
      analysisData = tempAnalysis;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        title: const Text('AI PREDICTIVE STOCK', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(onPressed: runAiAnalysis, icon: const Icon(Icons.refresh, color: Colors.blueAccent))
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : _buildDashboard(),
    );
  }

  Widget _buildDashboard() {
    if (analysisData.isEmpty) {
      return const Center(child: Text("No data for analysis yet", style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: analysisData.length,
      itemBuilder: (context, index) {
        final item = analysisData[index];
        return _buildStatusCard(item);
      },
    );
  }

  Widget _buildStatusCard(Map<String, dynamic> item) {
    double days = item['daysLeft'];
   
    Color color = days <= 3 ? Colors.redAccent : (days <= 7 ? Colors.orangeAccent : Colors.greenAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1D2136),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item['name'], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              _buildBadge(days),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (days / 15).clamp(0.0, 1.0),
              backgroundColor: Colors.white10,
              color: color,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _dataPoint("Stock", "${item['stock']}"),
              _dataPoint("Sales/Day", item['velocity'].toStringAsFixed(1)),
              _dataPoint("Status", days <= 3 ? "CRITICAL" : "STABLE"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBadge(double days) {
    String text = days > 30 ? "Safe" : "${days.toStringAsFixed(0)} Days Left";
    Color color = days <= 3 ? Colors.redAccent : (days <= 7 ? Colors.orangeAccent : Colors.greenAccent);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _dataPoint(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}