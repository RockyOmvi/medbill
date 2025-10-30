import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/db_service.dart';
import '../../../core/services/cloud_service.dart';
import '../models/store.dart';

final storeProvider = StateNotifierProvider<StoreNotifier, AsyncValue<Store?>>((ref) {
  return StoreNotifier(
    DatabaseService(),
    CloudService(),
  );
});

class StoreNotifier extends StateNotifier<AsyncValue<Store?>> {
  final DatabaseService _dbService;
  final CloudService _cloudService;

  StoreNotifier(this._dbService, this._cloudService) : super(const AsyncValue.loading()) {
    loadStore();
  }

  Future<void> loadStore() async {
    try {
      state = const AsyncValue.loading();
      final store = await _dbService.getStore();
      state = AsyncValue.data(store);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createStore({
    required String name,
    String? dlNumber,
    String? gstNumber,
    required String address,
    required String phone,
    String? email,
    String? logoPath,
    required String themeColor,
    required String currencySymbol,
  }) async {
    try {
      state = const AsyncValue.loading();

      final store = Store(
        name: name,
        dlNumber: dlNumber,
        gstNumber: gstNumber,
        address: address,
        phone: phone,
        email: email,
        logoPath: logoPath,
        themeColor: themeColor,
        currencySymbol: currencySymbol,
      );

      await _dbService.createStore(store);
      await _cloudService.syncData('stores', store.toJson(), '1');

      state = AsyncValue.data(store);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStore(Store store) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.updateStore(store);
      await _cloudService.syncData('stores', store.toJson(), store.id.toString());
      state = AsyncValue.data(store);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStoreLogo(String logoPath) async {
    final currentStore = state.value;
    if (currentStore == null) return;

    try {
      state = const AsyncValue.loading();
      final updatedStore = currentStore.copyWith(logoPath: logoPath);
      await _dbService.updateStore(updatedStore);
      await _cloudService.syncData('stores', updatedStore.toJson(), updatedStore.id.toString());
      state = AsyncValue.data(updatedStore);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateThemeColor(String themeColor) async {
    final currentStore = state.value;
    if (currentStore == null) return;

    try {
      state = const AsyncValue.loading();
      final updatedStore = currentStore.copyWith(themeColor: themeColor);
      await _dbService.updateStore(updatedStore);
      await _cloudService.syncData('stores', updatedStore.toJson(), updatedStore.id.toString());
      state = AsyncValue.data(updatedStore);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateCurrencySymbol(String currencySymbol) async {
    final currentStore = state.value;
    if (currentStore == null) return;

    try {
      state = const AsyncValue.loading();
      final updatedStore = currentStore.copyWith(currencySymbol: currencySymbol);
      await _dbService.updateStore(updatedStore);
      await _cloudService.syncData('stores', updatedStore.toJson(), updatedStore.id.toString());
      state = AsyncValue.data(updatedStore);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}