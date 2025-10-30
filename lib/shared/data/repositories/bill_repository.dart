import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/shared/domain/models/bill.dart';

class BillRepository {
  Future<Bill> createBill(Bill bill) async {
    final db = DatabaseService.instance;
    final tableName = bill.type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    final id = await db.insert(tableName, bill.toMap());
    return bill.copyWith(id: id);
  }

  Future<List<Bill>> getBills({
    required BillType type,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    int? offset,
  }) async {
    final db = DatabaseService.instance;
    final tableName = type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    
    String whereClause = '1=1';
    List<dynamic> whereArgs = [];

    if (search != null && search.isNotEmpty) {
      if (type == BillType.patient) {
        whereClause += ' AND patient_name LIKE ?';
        whereArgs.add('%$search%');
      } else {
        whereClause += ' AND (distributor_name LIKE ? OR bill_number LIKE ?)';
        whereArgs.addAll(['%$search%', '%$search%']);
      }
    }

    if (startDate != null) {
      whereClause += ' AND bill_date >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereClause += ' AND bill_date <= ?';
      whereArgs.add(endDate.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'bill_date DESC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => Bill.fromMap(maps[i], type));
  }

  Future<Bill?> getBill(int id, BillType type) async {
    final db = DatabaseService.instance;
    final tableName = type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Bill.fromMap(maps.first, type);
  }

  Future<int> updateBill(Bill bill) async {
    final db = DatabaseService.instance;
    final tableName = bill.type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    
    return await db.update(
      tableName,
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  Future<int> deleteBill(int id, BillType type) async {
    final db = DatabaseService.instance;
    final tableName = type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> getBillStatistics({
    required BillType type,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = DatabaseService.instance;
    final tableName = type == BillType.patient ? 'patient_bills' : 'distributor_bills';
    
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_bills,
        SUM(total_amount) as total_amount,
        SUM(CASE WHEN adjusted_amount IS NOT NULL THEN adjusted_amount ELSE total_amount END) as final_amount,
        SUM(CASE WHEN adjusted_amount IS NOT NULL THEN 1 ELSE 0 END) as adjusted_bills
      FROM $tableName
      WHERE bill_date BETWEEN ? AND ?
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    return result.first;
  }
}