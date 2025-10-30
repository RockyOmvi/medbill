import 'package:sqflite/sqflite.dart';
import '../services/db_service.dart';

class DatabaseMetrics {
  static Future<Map<String, dynamic>> getDatabaseSize() async {
    final db = await DatabaseService().database;
    final result = await db.rawQuery('SELECT page_count * page_size as size FROM pragma_page_count, pragma_page_size');
    final sizeInBytes = Sqflite.firstIntValue(result) ?? 0;
    
    return {
      'size_bytes': sizeInBytes,
      'size_mb': (sizeInBytes / (1024 * 1024)).toStringAsFixed(2),
    };
  }

  static Future<Map<String, int>> getTableRecordCounts() async {
    final db = await DatabaseService().database;
    final tables = [
      'medicines',
      'suppliers',
      'purchase_orders',
      'patient_bills',
      'distributor_bills',
      'stock_adjustments',
    ];

    final counts = <String, int>{};
    for (final table in tables) {
      final result = await db.rawQuery('SELECT COUNT(*) FROM $table');
      counts[table] = Sqflite.firstIntValue(result) ?? 0;
    }

    return counts;
  }

  static Future<List<Map<String, dynamic>>> getTableSizes() async {
    final db = await DatabaseService().database;
    final stats = <Map<String, dynamic>>[];

    final tables = await db.rawQuery('SELECT name FROM sqlite_master WHERE type = "table"');
    for (final table in tables) {
      final tableName = table['name'] as String;
      final count = await db.rawQuery('SELECT COUNT(*) as count FROM $tableName');
      final size = await db.rawQuery('''
        SELECT SUM("pgsize") as size 
        FROM dbstat 
        WHERE name = ?
      ''', [tableName]);

      stats.add({
        'table': tableName,
        'records': Sqflite.firstIntValue(count) ?? 0,
        'size_bytes': Sqflite.firstIntValue(size) ?? 0,
      });
    }

    return stats;
  }

  static Future<List<Map<String, dynamic>>> getIndexStats() async {
    final db = await DatabaseService().database;
    return db.rawQuery('''
      SELECT 
        name,
        tbl_name as table_name,
        sql
      FROM sqlite_master 
      WHERE type = 'index'
      ORDER BY tbl_name, name
    ''');
  }

  static Future<List<Map<String, dynamic>>> getSlowQueries() async {
    final db = await DatabaseService().database;
    return db.rawQuery('''
      SELECT *
      FROM sqlite_stat1
      ORDER BY stat DESC
      LIMIT 10
    ''');
  }

  static Future<void> analyze() async {
    final db = await DatabaseService().database;
    await db.execute('ANALYZE');
  }

  static Future<void> optimize() async {
    final db = await DatabaseService().database;
    
    // Rebuild indexes
    await db.execute('REINDEX');
    
    // Update statistics
    await db.execute('ANALYZE');
    
    // Compact database
    await db.execute('VACUUM');
  }

  static Future<void> vacuum() async {
    final db = await DatabaseService().database;
    await db.execute('VACUUM');
  }

  static Future<List<Map<String, dynamic>>> getIndexInfo() async {
    final db = await DatabaseService().database;
    return db.rawQuery('''
      SELECT 
        name,
        tbl_name as table_name,
        sql
      FROM sqlite_master 
      WHERE type = 'index'
      ORDER BY tbl_name, name
    ''');
  }
}