import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pos_app/services/database/db_helper.dart';
import '../models/product/product_model.dart';
import '../models/warehouse/warehouse_model.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var warehouses = <Warehouse>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var selectedWarehouseId = Rxn<int>();

  @override
  void onInit() {
    super.onInit();
    loadProducts();
    loadWarehouses();
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      final db = await initDatabase();
      
      String query = '''
        SELECT p.*, w.name as warehouse_name 
        FROM products p 
        LEFT JOIN warehouses w ON p.warehouse_id = w.id
        ORDER BY p.id DESC
      ''';
      
      final res = await db.rawQuery(query);
      products.value = res.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products: $e');
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> loadWarehouses() async {
    try {
      final db = await initDatabase();
      final res = await db.query('warehouses', orderBy: 'name');
      warehouses.value = res.map((map) => Warehouse.fromMap(map)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load warehouses: $e');
    }
  }

 
  List<Product> get filteredProducts {
    List<Product> filtered = List.from(products);
    

    if (selectedWarehouseId.value != null) {
      filtered = filtered.where((product) => 
        product.warehouseId == selectedWarehouseId.value
      ).toList();
    }
    
 
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(searchQuery.value.toLowerCase());
      }).toList();
    }
    
    return filtered;
  }


  Future<bool> addProduct(Product product) async {
    try {
      final db = await initDatabase();
      await db.insert('products', product.toMap());
      await loadProducts();
      Get.snackbar('Success', 'Product added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add product: $e');
      return false;
    }
  }


  Future<bool> updateProduct(Product product) async {
    try {
      final db = await initDatabase();
      await db.update(
        'products',
        product.toMap(),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      await loadProducts();
      Get.snackbar('Success', 'Product updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update product: $e');
      return false;
    }
  }


  Future<bool> deleteProduct(int productId) async {
    try {
      final db = await initDatabase();
      

      final linked = await db.query(
        'invoice_items',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
      
      if (linked.isNotEmpty) {
        Get.snackbar('Error', 'Cannot delete product linked to invoices');
        return false;
      }

      await db.delete('products', where: 'id = ?', whereArgs: [productId]);
      await loadProducts();
      Get.snackbar('Success', 'Product deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete product: $e');
      return false;
    }
  }


  Future<bool> updateStock(int productId, int newStock) async {
    try {
      final db = await initDatabase();
      await db.update(
        'products',
        {'stock': newStock},
        where: 'id = ?',
        whereArgs: [productId],
      );
      await loadProducts();
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update stock: $e');
      return false;
    }
  }


  Product? getProductById(int id) {
    try {
      return products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }


  void searchProducts(String query) {
    searchQuery.value = query;
  }


  void filterByWarehouse(int? warehouseId) {
    selectedWarehouseId.value = warehouseId;
  }


  void clearFilters() {
    searchQuery.value = '';
    selectedWarehouseId.value = null;
  }


  List<Product> get lowStockProducts {
    return products.where((product) => product.stock < 10 && product.stock > 0).toList();
  }


  List<Product> get outOfStockProducts {
    return products.where((product) => product.stock == 0).toList();
  }
}
