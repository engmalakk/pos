import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../sales/sales_screen.dart';
import '../products/products_screen.dart';
import '../customers/customers_screen.dart';
import '../warehouses/warehouses_screen.dart';
import '../reports/reports_screen.dart';
import '../users/users_screen.dart';
import '../ai/ai_screen.dart';
import '../returns/returns_screen.dart';
import '../invoices/invoice_screen.dart';
import '../../controllers/controllers/theme_controller.dart';
import '../../l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  final String userRole;
  const DashboardScreen({super.key, required this.userRole});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  bool canAccess(String feature) {
    if (widget.userRole == 'admin') return true;
    if (widget.userRole == 'cashier') {
      return ['Sales', 'Customers', 'Invoices', 'Reports', 'Returns'].contains(feature);
    }
    return feature == 'Reports';
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text(
          'Confirm Logout',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text('Logout'),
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
        title: const Text('Dashboard'),
        backgroundColor: Colors.deepPurple,
        actions: [
          // Theme toggle button
          GetBuilder<ThemeController>(
            builder: (themeController) => IconButton(
              icon: Icon(
                themeController.isDarkMode.value 
                  ? Icons.light_mode 
                  : Icons.dark_mode,
              ),
              tooltip: themeController.isDarkMode.value 
                ? 'Switch to Light Mode' 
                : 'Switch to Dark Mode',
              onPressed: () => themeController.toggleTheme(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardGrid();
      case 1:
        return SalesScreen();
      case 2:
        return const ProductsScreen();
      case 3:
        return const CustomersScreen();
      case 4:
        return const ReportsScreen();
      default:
        return _buildDashboardGrid();
    }
  }

  Widget _buildDashboardGrid() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
        children: [
          if (canAccess('Sales'))
            _dashboardButton(
              'POS',
              Icons.shopping_cart,
              () => _navigateTo(const SalesScreen()),
            ),
          if (canAccess('Products'))
            _dashboardButton(
              'Products',
              Icons.inventory,
              () => _navigateTo(const ProductsScreen()),
            ),
          if (canAccess('Customers'))
            _dashboardButton(
              'Customers',
              Icons.people_alt,
              () => _navigateTo(const CustomersScreen()),
            ),
          if (canAccess('Warehouses'))
            _dashboardButton(
              'Warehouses',
              Icons.warehouse,
              () => _navigateTo(const WarehousesScreen()),
            ),
          if (canAccess('Invoices'))
            _dashboardButton(
              'Invoices',
              Icons.receipt_long,
              () => _navigateTo(const InvoiceScreen()),
            ),
          if (canAccess('Reports'))
            _dashboardButton(
              'Reports',
              Icons.bar_chart,
              () => _navigateTo(const ReportsScreen()),
            ),
          if (canAccess('Users'))
            _dashboardButton(
              'Users',
              Icons.admin_panel_settings,
              () => _navigateTo(const UsersScreen()),
            ),
          if (widget.userRole == 'admin')
            _dashboardButton(
              'AI Alerts',
              Icons.smart_toy,
              () => _navigateTo(const AiInventoryScreen()),
            ),
          if (canAccess('Returns'))
            _dashboardButton(
              'Returns',
              Icons.assignment_return,
              () => _navigateTo(const ReturnsScreen()),
            ),
        ],
      ),
    );
  }

  Widget _dashboardButton(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3A1C71), Color(0xFF8E2DE2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      backgroundColor: Colors.deepPurple,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Sales',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory),
          label: 'Products',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Customers',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Reports',
        ),
      ],
    );
  }
}