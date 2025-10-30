import 'package:sqflite/sqflite.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/inventory/models/medicine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'medicine_repository.g.dart';

@Riverpod(keepAlive: true)
MedicineRepository medicineRepository(Ref ref) {
  final dbService = DatabaseService();
  return MedicineRepository(dbService);
}

class MedicineRepository {
  final DatabaseService _db;
  final String table = 'medicines';

  MedicineRepository(this._db);

  Future<List<Medicine>> getAllMedicines() async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(table);
    return maps.map((map) => Medicine.fromJson(map)).toList();
  }

  Future<Medicine?> getMedicineById(int id) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Medicine.fromJson(maps.first);
  }

  Future<List<Medicine>> getMedicinesByCategory(String category) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'category = ?',
      whereArgs: [category],
    );
    return maps.map((map) => Medicine.fromJson(map)).toList();
  }

  Future<int> addMedicine(Medicine medicine) async {
    final db = await _db.database;
    return await db.insert(table, medicine.toJson());
  }

  Future<int> updateMedicine(Medicine medicine) async {
    final db = await _db.database;
    return await db.update(
      table,
      medicine.toJson(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<int> deleteMedicine(int id) async {
    final db = await _db.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Medicine>> searchMedicines(String query) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'name LIKE ? OR manufacturer LIKE ? OR composition LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return maps.map((map) => Medicine.fromJson(map)).toList();
  }

  Future<List<Medicine>> getLowStockMedicines() async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT * FROM $table WHERE current_stock <= min_stock_level AND is_active = 1',
    );
    return maps.map((map) => Medicine.fromJson(map)).toList();
  }

  Future<List<Medicine>> getExpiringMedicines(DateTime cutoffDate) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'expiry_date <= ? AND is_active = 1',
      whereArgs: [cutoffDate.toIso8601String()],
    );
    return maps.map((map) => Medicine.fromJson(map)).toList();
  }

  Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        manufacturer TEXT NOT NULL,
        mrp REAL NOT NULL,
        purchase_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        current_stock INTEGER NOT NULL,
        min_stock_level INTEGER NOT NULL,
        batch_number TEXT NOT NULL,
        expiry_date TEXT NOT NULL,
        manufacture_date TEXT NOT NULL,
        description TEXT,
        category TEXT,
        composition TEXT,
        hsn_code TEXT,
        is_prescription_required INTEGER NOT NULL DEFAULT 0,
        pack_size TEXT,
        unit TEXT,
        location TEXT,
        barcode TEXT,
        last_restock_date TEXT,
        last_sale_date TEXT,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Create indices for frequently searched columns
    await db.execute('CREATE INDEX idx_medicine_name ON $table (name)');
    await db.execute('CREATE INDEX idx_medicine_manufacturer ON $table (manufacturer)');
    await db.execute('CREATE INDEX idx_medicine_category ON $table (category)');
    await db.execute('CREATE INDEX idx_medicine_barcode ON $table (barcode)');
  }
}