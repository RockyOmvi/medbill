import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;
  static const String databaseName = 'medbill.db';
  static const int databaseVersion = 1;

  // Transaction and batch operation methods
  static Future<T> transaction<T>(
      Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return db.transaction(action);
  }

  static Future<void> batch(Future<void> Function(Batch batch) action) async {
    final db = await database;
    final batch = db.batch();
    await action(batch);
    await batch.commit(noResult: true);
  }

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), databaseName);
    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Categories table
    await db.execute('''
      CREATE TABLE medicine_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000)
      )
    ''');

    // Tax rates table
    await db.execute('''
      CREATE TABLE tax_rates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rate REAL NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000)
      )
    ''');

    // Payment methods table
    await db.execute('''
      CREATE TABLE payment_methods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000)
      )
    ''');

    // Store table
    await db.execute('''
      CREATE TABLE stores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        gst_number TEXT,
        drug_license_number TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Medicine table
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        generic_name TEXT,
        manufacturer TEXT,
        batch_number TEXT,
        expiry_date INTEGER,
        mrp REAL NOT NULL,
        selling_price REAL NOT NULL,
        purchase_price REAL NOT NULL,
        stock_quantity INTEGER NOT NULL DEFAULT 0,
        reorder_level INTEGER NOT NULL DEFAULT 10,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Supplier table
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact_person TEXT,
        phone TEXT NOT NULL,
        email TEXT,
        address TEXT,
        gst_number TEXT,
        payment_terms TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Purchase Order table
    await db.execute('''
      CREATE TABLE purchase_orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER NOT NULL,
        order_date INTEGER NOT NULL,
        delivery_date INTEGER,
        status TEXT NOT NULL,
        invoice_number TEXT,
        total_amount REAL NOT NULL,
        payment_status TEXT,
        payment_date INTEGER,
        payment_reference TEXT,
        payment_terms TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
      )
    ''');

    // Purchase Order Items table
    await db.execute('''
      CREATE TABLE purchase_order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        purchase_order_id INTEGER NOT NULL,
        medicine_id INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        discount REAL,
        tax REAL,
        total_price REAL NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders (id),
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Stock Adjustments table
    await db.execute('''
      CREATE TABLE stock_adjustments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        adjustment_type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        reason TEXT NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Patient Bills table
    await db.execute('''
      CREATE TABLE patient_bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_name TEXT NOT NULL,
        patient_phone TEXT,
        doctor_name TEXT,
        prescription_id TEXT,
        bill_number TEXT NOT NULL,
        bill_date INTEGER NOT NULL,
        total_amount REAL NOT NULL,
        discount REAL,
        tax REAL,
        net_amount REAL NOT NULL,
        payment_method TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Patient Bill Items table
    await db.execute('''
      CREATE TABLE patient_bill_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bill_id INTEGER NOT NULL,
        medicine_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        discount REAL,
        tax REAL,
        total_price REAL NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (bill_id) REFERENCES patient_bills (id),
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Distributor Bills table
    await db.execute('''
      CREATE TABLE distributor_bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER NOT NULL,
        bill_number TEXT NOT NULL,
        bill_date INTEGER NOT NULL,
        due_date INTEGER,
        total_amount REAL NOT NULL,
        discount REAL,
        tax REAL,
        net_amount REAL NOT NULL,
        payment_method TEXT,
        payment_status TEXT NOT NULL,
        payment_reference TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
      )
    ''');

    // Distributor Bill Items table
    await db.execute('''
      CREATE TABLE distributor_bill_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bill_id INTEGER NOT NULL,
        medicine_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        discount REAL,
        tax REAL,
        total_price REAL NOT NULL,
        batch_number TEXT,
        expiry_date INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (bill_id) REFERENCES distributor_bills (id),
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_medicines_name ON medicines (name)');
    await db.execute('CREATE INDEX idx_suppliers_name ON suppliers (name)');
    await db.execute(
        'CREATE INDEX idx_purchase_orders_supplier ON purchase_orders (supplier_id)');
    await db.execute(
        'CREATE INDEX idx_patient_bills_date ON patient_bills (bill_date)');
    await db.execute(
        'CREATE INDEX idx_distributor_bills_date ON distributor_bills (bill_date)');
  }

  static Future<void> _onUpgrade(
      Database db, int oldVersion, int newVersion) async {
    // Handle database schema upgrades here
    if (oldVersion < 2) {
      // Add new tables or columns for version 2
    }
  }

  static Future<String> backup() async {
    final db = await database;
    await db.close();
    _database = null;

    final dbPath = join(await getDatabasesPath(), databaseName);
    final backupPath = join(await getDatabasesPath(),
        'backup_${DateTime.now().toIso8601String().replaceAll(':', '-')}.db');

    try {
      // Copy database file to backup location
      final dbFile = File(dbPath);
      await dbFile.copy(backupPath);
      return backupPath;
    } finally {
      // Reopen the database
      _database = await _initDatabase();
    }
  }

  static Future<bool> restore(String backupPath) async {
    final db = await database;
    await db.close();
    _database = null;

    final dbPath = join(await getDatabasesPath(), databaseName);

    try {
      // Verify backup file integrity
      final backupDb = await openDatabase(backupPath, readOnly: true);
      await backupDb.query('sqlite_master');
      await backupDb.close();

      // Copy backup file to database location
      final backupFile = File(backupPath);
      await backupFile.copy(dbPath);

      // Reopen the database
      _database = await _initDatabase();
      return true;
    } catch (e) {
      // If restore fails, reinitialize the database
      _database = await _initDatabase();
      return false;
    }
  }

  static Future<void> vacuum() async {
    final db = await database;
    await db.execute('VACUUM');
  }
}
