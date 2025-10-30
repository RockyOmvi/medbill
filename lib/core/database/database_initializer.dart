import 'package:sqflite/sqflite.dart';

class DatabaseInitializer {
  static Future<void> initialize(Database db) async {
    await _createTables(db);
    await _seedData(db);
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE medicines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        manufacturer TEXT NOT NULL,
        mrp REAL NOT NULL,
        purchasePrice REAL NOT NULL,
        sellingPrice REAL NOT NULL,
        currentStock INTEGER NOT NULL,
        minStockLevel INTEGER NOT NULL,
        batchNumber TEXT NOT NULL,
        expiryDate TEXT NOT NULL,
        manufactureDate TEXT NOT NULL,
        description TEXT,
        category TEXT,
        composition TEXT,
        hsnCode TEXT,
        isPrescriptionRequired INTEGER NOT NULL DEFAULT 0,
        packSize TEXT,
        unit TEXT,
        location TEXT,
        barcode TEXT,
        lastRestockDate TEXT,
        lastSaleDate TEXT,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE suppliers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contactPerson TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        address TEXT NOT NULL,
        gstNumber TEXT,
        dlNumber TEXT,
        bankName TEXT,
        accountNumber TEXT,
        ifscCode TEXT,
        panNumber TEXT,
        notes TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        lastOrderDate TEXT,
        additionalDetails TEXT
      )
    ''');
  }

  static Future<void> _seedData(Database db) async {
    // Seed data for medicines
    await db.insert('medicines', {
      'name': 'Paracetamol',
      'manufacturer': 'Generic',
      'mrp': 10.0,
      'purchasePrice': 5.0,
      'sellingPrice': 8.0,
      'currentStock': 100,
      'minStockLevel': 20,
      'batchNumber': '123',
      'expiryDate': '2025-12-31',
      'manufactureDate': '2023-01-01',
    });

    // Seed data for suppliers
    await db.insert('suppliers', {
      'name': 'Sun Pharma',
      'contactPerson': 'Mr. Sharma',
      'phone': '1234567890',
      'address': 'Mumbai',
    });
  }
}