import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();


  String get appName => _localizedValues[locale.languageCode]!['appName'] ?? 'POS System';
  String get ok => _localizedValues[locale.languageCode]!['ok'] ?? 'OK';
  String get cancel => _localizedValues[locale.languageCode]!['cancel'] ?? 'Cancel';
  String get save => _localizedValues[locale.languageCode]!['save'] ?? 'Save';
  String get delete => _localizedValues[locale.languageCode]!['delete'] ?? 'Delete';
  String get edit => _localizedValues[locale.languageCode]!['edit'] ?? 'Edit';
  String get add => _localizedValues[locale.languageCode]!['add'] ?? 'Add';
  String get search => _localizedValues[locale.languageCode]!['search'] ?? 'Search';
  String get loading => _localizedValues[locale.languageCode]!['loading'] ?? 'Loading';
  String get error => _localizedValues[locale.languageCode]!['error'] ?? 'Error';
  String get success => _localizedValues[locale.languageCode]!['success'] ?? 'Success';


  String get login => _localizedValues[locale.languageCode]!['login'] ?? 'Login';
  String get logout => _localizedValues[locale.languageCode]!['logout'] ?? 'Logout';
  String get username => _localizedValues[locale.languageCode]!['username'] ?? 'Username';
  String get password => _localizedValues[locale.languageCode]!['password'] ?? 'Password';
  String get loginTitle => _localizedValues[locale.languageCode]!['loginTitle'] ?? 'POS Login';

  String get dashboard => _localizedValues[locale.languageCode]!['dashboard'] ?? 'Dashboard';
  String get posTerminal => _localizedValues[locale.languageCode]!['posTerminal'] ?? 'POS Terminal';
  String get products => _localizedValues[locale.languageCode]!['products'] ?? 'Products';
  String get customers => _localizedValues[locale.languageCode]!['customers'] ?? 'Customers';
  String get warehouses => _localizedValues[locale.languageCode]!['warehouses'] ?? 'Warehouses';
  String get invoices => _localizedValues[locale.languageCode]!['invoices'] ?? 'Invoices';
  String get reports => _localizedValues[locale.languageCode]!['reports'] ?? 'Reports';
  String get users => _localizedValues[locale.languageCode]!['users'] ?? 'Users';
  String get returns => _localizedValues[locale.languageCode]!['returns'] ?? 'Returns';
  String get aiAlerts => _localizedValues[locale.languageCode]!['aiAlerts'] ?? 'AI Alerts';

  String get selectCustomer => _localizedValues[locale.languageCode]!['selectCustomer'] ?? 'Select Customer';
  String get cart => _localizedValues[locale.languageCode]!['cart'] ?? 'Cart';
  String get total => _localizedValues[locale.languageCode]!['total'] ?? 'Total';
  String get completeSale => _localizedValues[locale.languageCode]!['completeSale'] ?? 'Complete Sale';
  String get printReceipt => _localizedValues[locale.languageCode]!['printReceipt'] ?? 'Print Receipt';
  String get viewCart => _localizedValues[locale.languageCode]!['viewCart'] ?? 'View Cart';
  String get shoppingCart => _localizedValues[locale.languageCode]!['shoppingCart'] ?? 'Shopping Cart';
  String get cartEmpty => _localizedValues[locale.languageCode]!['cartEmpty'] ?? 'Your cart is empty';
  String get items => _localizedValues[locale.languageCode]!['items'] ?? 'items';

  String get productName => _localizedValues[locale.languageCode]!['productName'] ?? 'Product Name';
  String get price => _localizedValues[locale.languageCode]!['price'] ?? 'Price';
  String get quantity => _localizedValues[locale.languageCode]!['quantity'] ?? 'Quantity';
  String get stock => _localizedValues[locale.languageCode]!['stock'] ?? 'Stock';
  String get warehouse => _localizedValues[locale.languageCode]!['warehouse'] ?? 'Warehouse';
  String get addProduct => _localizedValues[locale.languageCode]!['addProduct'] ?? 'Add Product';
  String get editProduct => _localizedValues[locale.languageCode]!['editProduct'] ?? 'Edit Product';
  String get deleteProduct => _localizedValues[locale.languageCode]!['deleteProduct'] ?? 'Delete Product';
  String get productAdded => _localizedValues[locale.languageCode]!['productAdded'] ?? 'Product added successfully';
  String get productUpdated => _localizedValues[locale.languageCode]!['productUpdated'] ?? 'Product updated successfully';
  String get productDeleted => _localizedValues[locale.languageCode]!['productDeleted'] ?? 'Product deleted successfully';

  String get customerName => _localizedValues[locale.languageCode]!['customerName'] ?? 'Customer Name';
  String get phone => _localizedValues[locale.languageCode]!['phone'] ?? 'Phone';
  String get addCustomer => _localizedValues[locale.languageCode]!['addCustomer'] ?? 'Add Customer';
  String get editCustomer => _localizedValues[locale.languageCode]!['editCustomer'] ?? 'Edit Customer';
  String get deleteCustomer => _localizedValues[locale.languageCode]!['deleteCustomer'] ?? 'Delete Customer';
  String get customerAdded => _localizedValues[locale.languageCode]!['customerAdded'] ?? 'Customer added successfully';
  String get customerUpdated => _localizedValues[locale.languageCode]!['customerUpdated'] ?? 'Customer updated successfully';
  String get customerDeleted => _localizedValues[locale.languageCode]!['customerDeleted'] ?? 'Customer deleted successfully';
  String get noPhone => _localizedValues[locale.languageCode]!['noPhone'] ?? 'No Phone';

  String get confirmDelete => _localizedValues[locale.languageCode]!['confirmDelete'] ?? 'Confirm Delete';
  String get deleteConfirmMessage => _localizedValues[locale.languageCode]!['deleteConfirmMessage'] ?? 'Are you sure you want to delete';
  String get cannotDeleteLinked => _localizedValues[locale.languageCode]!['cannotDeleteLinked'] ?? 'Cannot delete item linked to other records';
  String get actionCannotUndone => _localizedValues[locale.languageCode]!['actionCannotUndone'] ?? 'This action cannot be undone';
  String get pleaseEnterName => _localizedValues[locale.languageCode]!['pleaseEnterName'] ?? 'Please enter name';
  String get pleaseSelectCustomer => _localizedValues[locale.languageCode]!['pleaseSelectCustomer'] ?? 'Please select customer';

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
 
      'appName': 'POS System',
      'ok': 'OK',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'add': 'Add',
      'search': 'Search',
      'loading': 'Loading',
      'error': 'Error',
      'success': 'Success',

      'login': 'Login',
      'logout': 'Logout',
      'username': 'Username',
      'password': 'Password',
      'loginTitle': 'POS Login',

      'dashboard': 'Dashboard',
      'posTerminal': 'POS Terminal',
      'products': 'Products',
      'customers': 'Customers',
      'warehouses': 'Warehouses',
      'invoices': 'Invoices',
      'reports': 'Reports',
      'users': 'Users',
      'returns': 'Returns',
      'aiAlerts': 'AI Alerts',


      'selectCustomer': 'Select Customer',
      'cart': 'Cart',
      'total': 'Total',
      'completeSale': 'Complete Sale',
      'printReceipt': 'Print Receipt',
      'viewCart': 'View Cart',
      'shoppingCart': 'Shopping Cart',
      'cartEmpty': 'Your cart is empty',
      'items': 'items',


      'productName': 'Product Name',
      'price': 'Price',
      'quantity': 'Quantity',
      'stock': 'Stock',
      'warehouse': 'Warehouse',
      'addProduct': 'Add Product',
      'editProduct': 'Edit Product',
      'deleteProduct': 'Delete Product',
      'productAdded': 'Product added successfully',
      'productUpdated': 'Product updated successfully',
      'productDeleted': 'Product deleted successfully',


      'customerName': 'Customer Name',
      'phone': 'Phone',
      'addCustomer': 'Add Customer',
      'editCustomer': 'Edit Customer',
      'deleteCustomer': 'Delete Customer',
      'customerAdded': 'Customer added successfully',
      'customerUpdated': 'Customer updated successfully',
      'customerDeleted': 'Customer deleted successfully',
      'noPhone': 'No Phone',

      'confirmDelete': 'Confirm Delete',
      'deleteConfirmMessage': 'Are you sure you want to delete',
      'cannotDeleteLinked': 'Cannot delete item linked to other records',
      'actionCannotUndone': 'This action cannot be undone',
      'pleaseEnterName': 'Please enter name',
      'pleaseSelectCustomer': 'Please select customer',
    },
    'ar': {

      'appName': 'نظام نقاط البيع',
      'ok': 'موافق',
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'delete': 'حذف',
      'edit': 'تعديل',
      'add': 'إضافة',
      'search': 'بحث',
      'loading': 'جاري التحميل',
      'error': 'خطأ',
      'success': 'نجح',

   
      'login': 'تسجيل الدخول',
      'logout': 'تسجيل الخروج',
      'username': 'اسم المستخدم',
      'password': 'كلمة المرور',
      'loginTitle': 'تسجيل دخول نظام POS',

      'dashboard': 'لوحة التحكم',
      'posTerminal': 'نقطة البيع',
      'products': 'المنتجات',
      'customers': 'العملاء',
      'warehouses': 'المخازن',
      'invoices': 'الفواتير',
      'reports': 'التقارير',
      'users': 'المستخدمون',
      'returns': 'المرتجعات',
      'aiAlerts': 'تنبيهات الذكاء الاصطناعي',


      'selectCustomer': 'اختر العميل',
      'cart': 'السلة',
      'total': 'الإجمالي',
      'completeSale': 'إتمام البيع',
      'printReceipt': 'طباعة الإيصال',
      'viewCart': 'عرض السلة',
      'shoppingCart': 'سلة التسوق',
      'cartEmpty': 'سلتك فارغة',
      'items': 'عناصر',


      'productName': 'اسم المنتج',
      'price': 'السعر',
      'quantity': 'الكمية',
      'stock': 'المخزون',
      'warehouse': 'المخزن',
      'addProduct': 'إضافة منتج',
      'editProduct': 'تعديل منتج',
      'deleteProduct': 'حذف منتج',
      'productAdded': 'تم إضافة المنتج بنجاح',
      'productUpdated': 'تم تحديث المنتج بنجاح',
      'productDeleted': 'تم حذف المنتج بنجاح',

      'customerName': 'اسم العميل',
      'phone': 'رقم الهاتف',
      'addCustomer': 'إضافة عميل',
      'editCustomer': 'تعديل عميل',
      'deleteCustomer': 'حذف عميل',
      'customerAdded': 'تم إضافة العميل بنجاح',
      'customerUpdated': 'تم تحديث العميل بنجاح',
      'customerDeleted': 'تم حذف العميل بنجاح',
      'noPhone': 'لا يوجد هاتف',


      'confirmDelete': 'تأكيد الحذف',
      'deleteConfirmMessage': 'هل أنت متأكد من حذف',
      'cannotDeleteLinked': 'لا يمكن حذف عنصر مرتبط بسجلات أخرى',
      'actionCannotUndone': 'هذا الإجراء لا يمكن التراجع عنه',
      'pleaseEnterName': 'يرجى إدخال الاسم',
      'pleaseSelectCustomer': 'يرجى اختيار العميل',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}
