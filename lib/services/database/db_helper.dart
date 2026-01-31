import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

Future<Database> initDatabase() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'pos.db');

  return await openDatabase(
    path,
    version: 4,
    onCreate: (Database db, int version) async {
     
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          role TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

    
      await db.insert('users', {
        'username': 'admin',
        'password': '1234',
        'role': 'admin'
      });
      await db.insert('users', {
        'username': 'cashier',
        'password': '1234',
        'role': 'cashier'
      });
      await db.insert('users', {
        'username': 'viewer',
        'password': '1234',
        'role': 'viewer'
      });

    
      await db.execute('''
        CREATE TABLE warehouses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          location TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

   
      await db.insert('warehouses', {
        'name': 'Main Warehouse',
        'location': 'Headquarters'
      });
      await db.insert('warehouses', {
        'name': 'Branch Warehouse',
        'location': 'Branch Location'
      });
      await db.insert('warehouses', {
        'name': 'Online Store',
        'location': 'Website'
      });

    
      await db.execute('''
        CREATE TABLE products(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          price REAL NOT NULL DEFAULT 0,
          stock INTEGER NOT NULL DEFAULT 0,
          warehouse_id INTEGER,
          barcode TEXT UNIQUE,
          category TEXT,
          description TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY(warehouse_id) REFERENCES warehouses(id) ON DELETE SET NULL
        )
      ''');

    
      await db.execute('''
        CREATE TABLE customers(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          phone TEXT UNIQUE,
          email TEXT,
          address TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

  
      await db.execute('''
        CREATE TABLE invoices(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          invoice_number TEXT UNIQUE,
          customer_id INTEGER NOT NULL,
          customer_name TEXT NOT NULL,
          total REAL NOT NULL DEFAULT 0,
          discount REAL DEFAULT 0,
          tax REAL DEFAULT 0,
          grand_total REAL NOT NULL DEFAULT 0,
          payment_method TEXT DEFAULT 'cash',
          status TEXT DEFAULT 'completed',
          date TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE CASCADE
        )
      ''');

    
      await db.execute('''
        CREATE TABLE invoice_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          invoice_id INTEGER NOT NULL,
          product_id INTEGER NOT NULL,
          product_name TEXT NOT NULL,
          quantity INTEGER NOT NULL DEFAULT 1,
          price REAL NOT NULL,
          total REAL NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY(invoice_id) REFERENCES invoices(id) ON DELETE CASCADE,
          FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
        )
      ''');

 
      await db.execute('''
        CREATE TABLE returns(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          invoice_id INTEGER NOT NULL,
          product_id INTEGER NOT NULL,
          product_name TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          reason TEXT,
          date TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY(invoice_id) REFERENCES invoices(id) ON DELETE CASCADE,
          FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
        )
      ''');

    
      await db.execute('''
        CREATE TABLE inventory_logs(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_id INTEGER NOT NULL,
          product_name TEXT NOT NULL,
          warehouse_id INTEGER,
          change_type TEXT NOT NULL, -- sale, return, adjustment, manual
          quantity_change INTEGER NOT NULL,
          previous_quantity INTEGER NOT NULL,
          new_quantity INTEGER NOT NULL,
          reference_id INTEGER, -- invoice_id or return_id
          reference_type TEXT,
          notes TEXT,
          date TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE,
          FOREIGN KEY(warehouse_id) REFERENCES warehouses(id) ON DELETE SET NULL
        )
      ''');

      await db.insert('products', {
        'name': 'Laptop Dell XPS 13',
        'price': 1299.99,
        'stock': 15,
        'warehouse_id': 1,
        'category': 'Electronics',
        'description': 'High-performance laptop with touch screen'
      });
      
      await db.insert('products', {
        'name': 'Wireless Mouse Logitech',
        'price': 29.99,
        'stock': 50,
        'warehouse_id': 2,
        'category': 'Accessories',
        'description': 'Ergonomic wireless mouse'
      });
      
      await db.insert('products', {
        'name': 'Mechanical Keyboard RGB',
        'price': 89.99,
        'stock': 30,
        'warehouse_id': 1,
        'category': 'Accessories',
        'description': 'Gaming keyboard with RGB lighting'
      });
      
      await db.insert('products', {
        'name': '27-inch Gaming Monitor',
        'price': 299.99,
        'stock': 20,
        'warehouse_id': 1,
        'category': 'Monitors',
        'description': '144Hz gaming monitor'
      });
      
      await db.insert('products', {
        'name': 'USB-C Cable 3m',
        'price': 12.99,
        'stock': 100,
        'warehouse_id': 3,
        'category': 'Cables',
        'description': 'Fast charging USB-C cable'
      });
      
      await db.insert('products', {
        'name': 'Laptop Bag',
        'price': 49.99,
        'stock': 25,
        'warehouse_id': 2,
        'category': 'Bags',
        'description': 'Waterproof laptop backpack'
      });
      
      await db.insert('products', {
        'name': 'External Hard Drive 1TB',
        'price': 79.99,
        'stock': 40,
        'warehouse_id': 1,
        'category': 'Storage',
        'description': 'Portable external hard drive'
      });
      
      await db.insert('products', {
        'name': 'Wireless Earbuds',
        'price': 59.99,
        'stock': 60,
        'warehouse_id': 3,
        'category': 'Audio',
        'description': 'Bluetooth earbuds with case'
      });

      // العملاء
      await db.insert('customers', {
        'name': 'Walk-in Customer',
        'phone': '000-000-0000',
        'email': 'walkin@example.com'
      });
      
      await db.insert('customers', {
        'name': 'John Smith',
        'phone': '555-123-4567',
        'email': 'john.smith@email.com',
        'address': '123 Main St, City'
      });
      
      await db.insert('customers', {
        'name': 'Sarah Johnson',
        'phone': '555-987-6543',
        'email': 'sarah.j@company.com',
        'address': '456 Oak Ave, Town'
      });
      
      await db.insert('customers', {
        'name': 'Mike Wilson',
        'phone': '555-555-1212',
        'email': 'mike.wilson@business.com',
        'address': '789 Pine Rd, Village'
      });

    
      final now = DateTime.now().toIso8601String();
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String();
      
     
      final invoice1Id = await db.insert('invoices', {
        'invoice_number': 'INV-${DateTime.now().millisecondsSinceEpoch}',
        'customer_id': 2,
        'customer_name': 'John Smith',
        'total': 1389.98,
        'grand_total': 1389.98,
        'date': yesterday,
        'payment_method': 'credit_card',
        'status': 'completed'
      });

      await db.insert('invoice_items', {
        'invoice_id': invoice1Id,
        'product_id': 1,
        'product_name': 'Laptop Dell XPS 13',
        'quantity': 1,
        'price': 1299.99,
        'total': 1299.99
      });

      await db.insert('invoice_items', {
        'invoice_id': invoice1Id,
        'product_id': 2,
        'product_name': 'Wireless Mouse Logitech',
        'quantity': 3,
        'price': 29.99,
        'total': 89.97
      });

     
      final invoice2Id = await db.insert('invoices', {
        'invoice_number': 'INV-${DateTime.now().millisecondsSinceEpoch + 1}',
        'customer_id': 3,
        'customer_name': 'Sarah Johnson',
        'total': 449.97,
        'grand_total': 449.97,
        'date': now,
        'payment_method': 'cash',
        'status': 'completed'
      });

      await db.insert('invoice_items', {
        'invoice_id': invoice2Id,
        'product_id': 3,
        'product_name': 'Mechanical Keyboard RGB',
        'quantity': 5,
        'price': 89.99,
        'total': 449.95
      });

     
      await db.update('products', {'stock': 14}, where: 'id = ?', whereArgs: [1]);
      await db.update('products', {'stock': 47}, where: 'id = ?', whereArgs: [2]);
      await db.update('products', {'stock': 25}, where: 'id = ?', whereArgs: [3]);

     
      await db.insert('inventory_logs', {
        'product_id': 1,
        'product_name': 'Laptop Dell XPS 13',
        'warehouse_id': 1,
        'change_type': 'sale',
        'quantity_change': -1,
        'previous_quantity': 15,
        'new_quantity': 14,
        'reference_id': invoice1Id,
        'reference_type': 'invoice',
        'date': yesterday,
        'notes': 'Sold to John Smith'
      });

      await db.insert('inventory_logs', {
        'product_id': 2,
        'product_name': 'Wireless Mouse Logitech',
        'warehouse_id': 2,
        'change_type': 'sale',
        'quantity_change': -3,
        'previous_quantity': 50,
        'new_quantity': 47,
        'reference_id': invoice1Id,
        'reference_type': 'invoice',
        'date': yesterday,
        'notes': 'Sold to John Smith'
      });

      await db.insert('inventory_logs', {
        'product_id': 3,
        'product_name': 'Mechanical Keyboard RGB',
        'warehouse_id': 1,
        'change_type': 'sale',
        'quantity_change': -5,
        'previous_quantity': 30,
        'new_quantity': 25,
        'reference_id': invoice2Id,
        'reference_type': 'invoice',
        'date': now,
        'notes': 'Sold to Sarah Johnson'
      });

      print('✅ Database created successfully with sample data');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      print('🔄 Upgrading database from version $oldVersion to $newVersion');
      
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE invoices ADD COLUMN customer_name TEXT');
        await db.execute('ALTER TABLE products ADD COLUMN stock INTEGER DEFAULT 0');
      }
      
      if (oldVersion < 3) {
        await db.execute('ALTER TABLE products ADD COLUMN warehouse_id INTEGER');
        await db.execute('ALTER TABLE products ADD COLUMN category TEXT');
        await db.execute('ALTER TABLE products ADD COLUMN description TEXT');
        await db.execute('ALTER TABLE products ADD COLUMN barcode TEXT UNIQUE');
        await db.execute('ALTER TABLE products ADD COLUMN updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
        
        await db.execute('ALTER TABLE customers ADD COLUMN email TEXT');
        await db.execute('ALTER TABLE customers ADD COLUMN address TEXT');
        
        await db.execute('ALTER TABLE invoices ADD COLUMN invoice_number TEXT UNIQUE');
        await db.execute('ALTER TABLE invoices ADD COLUMN discount REAL DEFAULT 0');
        await db.execute('ALTER TABLE invoices ADD COLUMN tax REAL DEFAULT 0');
        await db.execute('ALTER TABLE invoices ADD COLUMN grand_total REAL NOT NULL DEFAULT 0');
        await db.execute('ALTER TABLE invoices ADD COLUMN payment_method TEXT DEFAULT "cash"');
        await db.execute('ALTER TABLE invoices ADD COLUMN status TEXT DEFAULT "completed"');
        
        await db.execute('ALTER TABLE invoice_items ADD COLUMN product_name TEXT NOT NULL');
        await db.execute('ALTER TABLE invoice_items ADD COLUMN total REAL NOT NULL');
        
        
        await db.execute('''
          CREATE TABLE IF NOT EXISTS returns(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            product_name TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            reason TEXT,
            date TEXT NOT NULL,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY(invoice_id) REFERENCES invoices(id) ON DELETE CASCADE,
            FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
          )
        ''');
        
        await db.execute('''
          CREATE TABLE IF NOT EXISTS inventory_logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            product_name TEXT NOT NULL,
            warehouse_id INTEGER,
            change_type TEXT NOT NULL,
            quantity_change INTEGER NOT NULL,
            previous_quantity INTEGER NOT NULL,
            new_quantity INTEGER NOT NULL,
            reference_id INTEGER,
            reference_type TEXT,
            notes TEXT,
            date TEXT NOT NULL,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE,
            FOREIGN KEY(warehouse_id) REFERENCES warehouses(id) ON DELETE SET NULL
          )
        ''');
      }
      
      if (oldVersion < 4) {
       
        await db.execute('ALTER TABLE users ADD COLUMN created_at TEXT DEFAULT CURRENT_TIMESTAMP');
        await db.execute('ALTER TABLE warehouses ADD COLUMN location TEXT');
        await db.execute('ALTER TABLE warehouses ADD COLUMN created_at TEXT DEFAULT CURRENT_TIMESTAMP');
      }
      
      print('✅ Database upgrade completed');
    },
    onDowngrade: (db, oldVersion, newVersion) async {
      print('⚠️ Database downgrade requested from $oldVersion to $newVersion');
    },
  );
}