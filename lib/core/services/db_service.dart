import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:medbill/shared/domain/models/bill.dart';
import 'package:medbill/features/store/models/store.dart';
import 'package:medbill/features/inventory/models/inventory_item.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

class DatabaseService {
  static Database? _database;
  static const String dbName = 'medbill.db';
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    await initialize();
    return _database!;
  }
  
  // Bill methods
  Future<List<Bill>> getBills() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('patient_bills');
    return List.generate(maps.length, (i) => Bill.fromMap(maps[i], BillType.patient));
  }
  
  Future<int> addBill(Bill bill) async {
    final db = await database;
    return await db.insert('patient_bills', bill.toMap());
  }
  
  Future<int> updateBill(Bill bill) async {
    final db = await database;
    return await db.update(
      'patient_bills',
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }
  
  Future<int> deleteBill(int id) async {
    final db = await database;
    return await db.delete(
      'patient_bills',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Future<List<Bill>> searchBills(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patient_bills',
      where: 'patient_name LIKE ? OR bill_number LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Bill.fromMap(maps[i], BillType.patient));
  }
  
  Future<List<Bill>> filterBills(BillType type, {DateTime? startDate, DateTime? endDate}) async {
    final db = await database;
    String whereClause = 'type = ?';
    List<dynamic> whereArgs = [type.toString()];
    
    if (startDate != null) {
      whereClause += ' AND date >= ?';
      whereArgs.add(startDate.toIso8601String());
    }
    
    if (endDate != null) {
      whereClause += ' AND date <= ?';
      whereArgs.add(endDate.toIso8601String());
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'patient_bills',
      where: whereClause,
      whereArgs: whereArgs,
    );
    return List.generate(maps.length, (i) => Bill.fromMap(maps[i], BillType.patient));
  }
  
  Future<List<Bill>> getBillsInRange(DateTime startDate, DateTime endDate) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patient_bills',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
    );
    return List.generate(maps.length, (i) => Bill.fromMap(maps[i], BillType.patient));
  }

  static Future<void> initialize() async {
    // Skip initialization on web - will use Firestore/IndexedDB instead
    if (kIsWeb) {
      return;
    }
    
    // Use FFI for desktop platforms
    if (defaultTargetPlatform == TargetPlatform.windows || 
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      _database = await databaseFactoryFfi.openDatabase(
        join(await getDatabasesPath(), dbName),
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
    } else {
      // Use regular sqflite for mobile platforms
      _database = await openDatabase(
        join(await getDatabasesPath(), dbName),
        version: 1,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Stores table
    await db.execute('''
      CREATE TABLE stores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dl_number TEXT,
        gst_number TEXT,
        address TEXT,
        phone TEXT,
        email TEXT,
        logo_path TEXT,
        theme_color TEXT,
        currency_symbol TEXT DEFAULT '₹',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Patient bills table
    await db.execute('''
      CREATE TABLE patient_bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        patient_id INTEGER,
        bill_date TEXT NOT NULL,
        total_amount REAL NOT NULL,
        adjusted_amount REAL,
        adjustment_note TEXT,
        image_path TEXT,
        payment_status TEXT DEFAULT 'pending',
        payment_method TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id),
        FOREIGN KEY (patient_id) REFERENCES customers (id)
      )
    ''');

    // Distributor bills table
    await db.execute('''
      CREATE TABLE distributor_bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        supplier_id INTEGER,
        bill_number TEXT,
        bill_date TEXT NOT NULL,
        total_amount REAL NOT NULL,
        adjusted_amount REAL,
        adjustment_note TEXT,
        image_path TEXT,
        payment_status TEXT DEFAULT 'pending',
        payment_method TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id),
        FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
      )
    ''');

    // Inventory table
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        medicine_name TEXT NOT NULL,
        generic_name TEXT,
        manufacturer TEXT,
        batch_number TEXT,
        expiry_date TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        min_quantity INTEGER DEFAULT 10,
        purchase_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        location TEXT,
        category TEXT,
        requires_prescription BOOLEAN DEFAULT 0,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id)
      )
    ''');

    // Customers table
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT,
        loyalty_points INTEGER DEFAULT 0,
        last_visit TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id)
      )
    ''');

    // Suppliers table
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        name TEXT NOT NULL,
        contact_person TEXT,
        phone TEXT,
        email TEXT,
        gst_number TEXT,
        dl_number TEXT,
        address TEXT,
        payment_terms TEXT,
        credit_limit REAL,
        current_credit REAL DEFAULT 0,
        rating INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id)
      )
    ''');

    // Medicine details table
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        generic_name TEXT,
        manufacturer TEXT,
        category TEXT,
        requires_prescription BOOLEAN DEFAULT 0,
        composition TEXT,
        dosage_form TEXT,
        strength TEXT,
        contraindications TEXT,
        side_effects TEXT,
        storage_conditions TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Bill items table
    await db.execute('''
      CREATE TABLE bill_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bill_type TEXT NOT NULL,
        bill_id INTEGER NOT NULL,
        medicine_id INTEGER,
        inventory_id INTEGER,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        discount REAL DEFAULT 0,
        total_price REAL NOT NULL,
        batch_number TEXT,
        expiry_date TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id),
        FOREIGN KEY (inventory_id) REFERENCES inventory (id)
      )
    ''');

    // Purchase orders table
    await db.execute('''
      CREATE TABLE purchase_orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        supplier_id INTEGER,
        order_number TEXT,
        order_date TEXT NOT NULL,
        expected_delivery TEXT,
        status TEXT DEFAULT 'pending',
        total_amount REAL NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id),
        FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
      )
    ''');

    // Purchase order items table
    await db.execute('''
      CREATE TABLE purchase_order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        purchase_order_id INTEGER,
        medicine_id INTEGER,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        total_price REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders (id),
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Audit log table
    await db.execute('''
      CREATE TABLE audit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_id INTEGER,
        user_id INTEGER,
        action TEXT NOT NULL,
        table_name TEXT NOT NULL,
        record_id INTEGER,
        old_values TEXT,
        new_values TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (store_id) REFERENCES stores (id)
      )
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
  }

  // Store methods
  Future<Store?> getStore() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('stores', limit: 1);
    if (maps.isEmpty) return null;
    return Store.fromMap(maps.first);
  }

  Future<int> createStore(Store store) async {
    final db = await database;
    return await db.insert('stores', store.toMap());
  }

  Future<int> updateStore(Store store) async {
    final db = await database;
    return await db.update(
      'stores',
      store.toMap(),
      where: 'id = ?',
      whereArgs: [store.id],
    );
  }

  // Inventory methods
  Future<List<InventoryItem>> getInventory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('inventory');
    return List.generate(maps.length, (i) => InventoryItem.fromMap(maps[i]));
  }

  Future<int> addInventoryItem(InventoryItem item) async {
    final db = await database;
    return await db.insert('inventory', item.toMap());
  }

  Future<int> updateInventoryItem(InventoryItem item) async {
    final db = await database;
    return await db.update(
      'inventory',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteInventoryItem(int id) async {
    final db = await database;
    return await db.delete(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<InventoryItem>> searchInventory(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'inventory',
      where: 'medicine_name LIKE ?',
      whereArgs: ['%$query%'],
    );
    return List.generate(maps.length, (i) => InventoryItem.fromMap(maps[i]));
  }

  Future<int> adjustInventoryStock(int itemId, int adjustment, String reason, String? reference) async {
    final db = await database;
    
    // Update inventory quantity
    await db.rawUpdate(
      'UPDATE inventory SET quantity = quantity + ? WHERE id = ?',
      [adjustment, itemId],
    );
    
    // Log the adjustment
    return await db.insert('stock_adjustments', {
      'item_id': itemId,
      'adjustment': adjustment,
      'reason': reason,
      'reference': reference,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Database get instance {
    if (_database == null) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _database!;
  }
}