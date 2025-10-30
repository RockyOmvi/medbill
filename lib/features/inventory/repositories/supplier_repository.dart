import 'package:sqflite/sqflite.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/inventory/models/supplier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  final dbService = DatabaseService();
  return SupplierRepository(dbService);
});

class SupplierRepository {
  final DatabaseService _dbService;
  static const String _table = 'suppliers';

  SupplierRepository(this._dbService);

  Future<List<Supplier>> getAllSuppliers() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(_table);
    return maps.map((map) => Supplier.fromJson(map)).toList();
  }

  Future<Supplier?> getSupplierById(int id) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Supplier.fromJson(maps.first);
  }

  Future<int> addSupplier(Supplier supplier) async {
    final db = await _dbService.database;
    return await db.insert(_table, supplier.toJson());
  }

  Future<int> updateSupplier(Supplier supplier) async {
    final db = await _dbService.database;
    return await db.update(
      _table,
      supplier.toJson(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Supplier>> searchSuppliers(String query) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      _table,
      where: 'name LIKE ? OR contact_person LIKE ? OR phone LIKE ? OR email LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
    );
    return maps.map((map) => Supplier.fromJson(map)).toList();
  }

  Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact_person TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        address TEXT NOT NULL,
        gst_number TEXT,
        dl_number TEXT,
        bank_name TEXT,
        account_number TEXT,
        ifsc_code TEXT,
        pan_number TEXT,
        notes TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        last_order_date TEXT,
        additional_details TEXT
      )
    ''');

    // Create indices for frequently searched columns
    await db.execute('CREATE INDEX idx_supplier_name ON $_table (name)');
    await db.execute('CREATE INDEX idx_supplier_phone ON $_table (phone)');
    await db.execute('CREATE INDEX idx_supplier_gst ON $_table (gst_number)');
  }
}