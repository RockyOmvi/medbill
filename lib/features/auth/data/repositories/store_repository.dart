import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/store/models/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  final dbService = DatabaseService();
  return StoreRepository(dbService);
});

class StoreRepository {
  final DatabaseService _dbService;
  static const String _table = 'stores';

  StoreRepository(this._dbService);

  Future<Store> createStore(Store store) async {
    final db = await _dbService.database;
    final id = await db.insert(_table, store.toJson());
    return store.copyWith(id: id);
  }

  Future<Store?> getStore(int id) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Store.fromJson(maps.first);
  }

  Future<Store?> getFirstStore() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      _table,
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Store.fromJson(maps.first);
  }

  Future<List<Store>> getAllStores() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(_table);
    return List.generate(maps.length, (i) => Store.fromJson(maps[i]));
  }

  Future<int> updateStore(Store store) async {
    final db = await _dbService.database;
    return await db.update(
      _table,
      store.toJson(),
      where: 'id = ?',
      whereArgs: [store.id],
    );
  }

  Future<int> deleteStore(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
