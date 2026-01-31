import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pos_app/services/database/db_helper.dart';
import '../models/customer/customer_model.dart';

class CustomerController extends GetxController {
  var customers = <Customer>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCustomers();
  }


  Future<void> loadCustomers() async {
    try {
      isLoading.value = true;
      final db = await initDatabase();
      final res = await db.query('customers', orderBy: 'id DESC');
      
      customers.value = res.map((map) => Customer.fromMap(map)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load customers: $e');
    } finally {
      isLoading.value = false;
    }
  }


  List<Customer> get filteredCustomers {
    if (searchQuery.value.isEmpty) {
      return customers;
    }
    
    return customers.where((customer) {
      return customer.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          (customer.phone?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false);
    }).toList();
  }

  Future<bool> addCustomer(Customer customer) async {
    try {
      final db = await initDatabase();
      await db.insert('customers', customer.toMap());
      await loadCustomers();
      Get.snackbar('Success', 'Customer added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add customer: $e');
      return false;
    }
  }

  
  Future<bool> updateCustomer(Customer customer) async {
    try {
      final db = await initDatabase();
      await db.update(
        'customers',
        customer.toMap(),
        where: 'id = ?',
        whereArgs: [customer.id],
      );
      await loadCustomers();
      Get.snackbar('Success', 'Customer updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update customer: $e');
      return false;
    }
  }


  Future<bool> deleteCustomer(int customerId) async {
    try {
      final db = await initDatabase();
      
  
      final linked = await db.query(
        'invoices',
        where: 'customer_id = ?',
        whereArgs: [customerId],
      );
      
      if (linked.isNotEmpty) {
        Get.snackbar('Error', 'Cannot delete customer linked to invoices');
        return false;
      }

      await db.delete('customers', where: 'id = ?', whereArgs: [customerId]);
      await loadCustomers();
      Get.snackbar('Success', 'Customer deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete customer: $e');
      return false;
    }
  }


  Customer? getCustomerById(int id) {
    try {
      return customers.firstWhere((customer) => customer.id == id);
    } catch (e) {
      return null;
    }
  }

 
  void searchCustomers(String query) {
    searchQuery.value = query;
  }


  void clearSearch() {
    searchQuery.value = '';
  }
}
