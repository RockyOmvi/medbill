import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/store/models/store.dart';
import '../../../features/auth/data/repositories/store_repository.dart';
import '../../../core/services/db_service.dart';

// Use the existing provider from store_repository.dart instead
final databaseServiceProvider = Provider<DatabaseService>((ref) => DatabaseService());

final storeRepositoryProvider = Provider((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return StoreRepository(dbService);
});

final currentStoreProvider = StateNotifierProvider<CurrentStoreNotifier, AsyncValue<Store?>>((ref) {
  final repository = ref.watch(storeRepositoryProvider);
  return CurrentStoreNotifier(repository);
});

class CurrentStoreNotifier extends StateNotifier<AsyncValue<Store?>> {
  final StoreRepository _repository;

  CurrentStoreNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadCurrentStore();
  }

  Future<void> loadCurrentStore() async {
    try {
      state = const AsyncValue.loading();
      final store = await _repository.getFirstStore();
      state = AsyncValue.data(store);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> createStore(Store store) async {
    try {
      state = const AsyncValue.loading();
      final createdStore = await _repository.createStore(store);
      state = AsyncValue.data(createdStore);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateStore(Store store) async {
    try {
      state = const AsyncValue.loading();
      await _repository.updateStore(store);
      state = AsyncValue.data(store);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}