import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/inventory/models/inventory_item.dart';
import 'package:medbill/features/inventory/models/low_stock_alert.dart';

final inventoryProvider = StateNotifierProvider<InventoryNotifier, AsyncValue<List<InventoryItem>>>((ref) {
  return InventoryNotifier(
    DatabaseService(),
  );
});

final lowStockAlertsProvider = StreamProvider<List<LowStockAlert>>((ref) {
  final notifier = ref.watch(inventoryProvider.notifier);
  return notifier.getLowStockAlerts();
});

class InventoryNotifier extends StateNotifier<AsyncValue<List<InventoryItem>>> {
  final DatabaseService _dbService;

  InventoryNotifier(
    this._dbService,
  ) : super(const AsyncValue.loading()) {
    loadInventory();
  }

  Future<void> loadInventory() async {
    try {
      state = const AsyncValue.loading();
      final inventory = await _dbService.getInventory();
      state = AsyncValue.data(inventory);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addItem(InventoryItem item) async {
    try {
      state = const AsyncValue.loading();
      
      await _dbService.addInventoryItem(item);
      
      await loadInventory();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateItem(InventoryItem item) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.updateInventoryItem(item);
      await loadInventory();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.deleteInventoryItem(id);
      await loadInventory();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Stream<List<LowStockAlert>> getLowStockAlerts() async* {
    while (true) {
      try {
        final inventory = await _dbService.getInventory();
        final alerts = inventory
            .where((item) => item.quantity <= item.minQuantity)
            .map((item) => LowStockAlert(
                  itemId: item.id!,
                  medicineName: item.medicineName,
                  currentQuantity: item.quantity,
                  minQuantity: item.minQuantity,
                  expiryDate: item.expiryDate,
                ))
            .toList();
        yield alerts;
      } catch (e) {
        // Handle error
      }
      await Future.delayed(const Duration(minutes: 5));
    }
  }

  Future<List<InventoryItem>> searchInventory(String query) async {
    try {
      final items = await _dbService.searchInventory(query);
      return items;
    } catch (e) {
      throw Exception('Failed to search inventory: $e');
    }
  }

  Future<Map<String, dynamic>> getInventoryStatistics() async {
    try {
      final inventory = await _dbService.getInventory();
      // Simple statistics calculation
      final totalItems = inventory.length;
      final lowStockItems = inventory.where((i) => i.quantity <= i.minQuantity).length;
      final totalValue = inventory.fold<double>(0, (sum, item) => sum + (item.quantity * item.unitPrice));
      
      return {
        'totalItems': totalItems,
        'lowStockItems': lowStockItems,
        'totalValue': totalValue,
      };
    } catch (e) {
      throw Exception('Failed to get inventory statistics: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMedicineAlternatives(String medicineName) async {
    try {
      // Mock alternatives for now
      return [
        {'name': 'Alternative 1', 'price': 100.0},
        {'name': 'Alternative 2', 'price': 120.0},
      ];
    } catch (e) {
      throw Exception('Failed to get medicine alternatives: $e');
    }
  }

  Future<void> adjustStock(
    int itemId,
    int adjustment,
    String reason,
    String? reference,
  ) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.adjustInventoryStock(itemId, adjustment, reason, reference);
      await loadInventory();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}