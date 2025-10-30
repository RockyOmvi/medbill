import 'package:sqflite/sqflite.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/inventory/models/stock_adjustment.dart';
import 'package:medbill/features/inventory/repositories/medicine_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'stock_adjustment_repository.g.dart';

@Riverpod(keepAlive: true)
StockAdjustmentRepository stockAdjustmentRepository(Ref ref) {
  final dbService = DatabaseService();
  final medicineRepo = ref.watch(medicineRepositoryProvider);
  return StockAdjustmentRepository(dbService, medicineRepo);
}

class StockAdjustmentRepository {
  final DatabaseService _db;
  final MedicineRepository _medicineRepo;
  final String table = 'stock_adjustments';

  StockAdjustmentRepository(this._db, this._medicineRepo);

  Future<List<StockAdjustment>> getAllAdjustments() async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(table);
    return Future.wait(maps.map((map) => _buildStockAdjustment(map)));
  }

  Future<StockAdjustment?> getAdjustmentById(int id) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return _buildStockAdjustment(maps.first);
  }

  Future<List<StockAdjustment>> getAdjustmentsByMedicine(int medicineId) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'medicine_id = ?',
      whereArgs: [medicineId],
    );
    return Future.wait(maps.map((map) => _buildStockAdjustment(map)));
  }

  Future<int> addAdjustment(StockAdjustment adjustment) async {
    final db = await _db.database;
    return await db.insert(table, {
      'medicine_id': adjustment.medicine.id,
      'date': adjustment.date.toIso8601String(),
      'quantity': adjustment.quantity,
      'type': adjustment.type,
      'reason': adjustment.reason,
      'notes': adjustment.notes,
      'authorized_by': adjustment.authorizedBy,
      'additional_details': adjustment.additionalDetails.toString(),
    });
  }

  Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        type TEXT NOT NULL,
        reason TEXT NOT NULL,
        notes TEXT,
        authorized_by TEXT,
        additional_details TEXT,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    await db.execute('CREATE INDEX idx_medicine_id ON $table (medicine_id)');
    await db.execute('CREATE INDEX idx_adjustment_date ON $table (date)');
  }

  Future<StockAdjustment> _buildStockAdjustment(
    Map<String, dynamic> map,
  ) async {
    final medicine = await _medicineRepo.getMedicineById(map['medicine_id']);
    if (medicine == null) {
      throw Exception('Medicine not found');
    }

    return StockAdjustment(
      id: map['id'],
      medicine: medicine,
      date: DateTime.parse(map['date']),
      quantity: map['quantity'],
      type: map['type'],
      reason: map['reason'],
      notes: map['notes'],
      authorizedBy: map['authorized_by'],
      additionalDetails: map['additional_details'] != null
          ? Map<String, dynamic>.from(
              map['additional_details'] as Map<String, dynamic>,
            )
          : {},
    );
  }
}