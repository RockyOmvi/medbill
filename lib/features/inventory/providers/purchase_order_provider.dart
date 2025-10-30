import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:medbill/features/inventory/models/purchase_order.dart';
import 'package:medbill/features/inventory/repositories/purchase_order_repository.dart';

part 'purchase_order_provider.g.dart';

@Riverpod(keepAlive: true)
class PurchaseOrderProvider extends _$PurchaseOrderProvider {
  late final PurchaseOrderRepository _repository;

  @override
  FutureOr<List<PurchaseOrder>> build() {
    _repository = ref.read(purchaseOrderRepositoryProvider);
    return _fetchPurchaseOrders();
  }

  Future<List<PurchaseOrder>> _fetchPurchaseOrders() async {
    try {
      return await _repository.getAllPurchaseOrders();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return [];
    }
  }

  Future<void> addPurchaseOrder(PurchaseOrder order) async {
    try {
      await _repository.addPurchaseOrder(order);
      await _refreshPurchaseOrders();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updatePurchaseOrder(PurchaseOrder order) async {
    try {
      await _repository.updatePurchaseOrder(order);
      await _refreshPurchaseOrders();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deletePurchaseOrder(int id) async {
    try {
      await _repository.deletePurchaseOrder(id);
      await _refreshPurchaseOrders();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateOrderStatus(int id, String status) async {
    try {
      final order = state.value?.firstWhere((o) => o.id == id);
      if (order != null) {
        final updatedOrder = order.copyWith(status: status);
        await updatePurchaseOrder(updatedOrder);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updatePaymentStatus(
    int id,
    String paymentStatus, {
    String? paymentReference,
  }) async {
    try {
      final order = state.value?.firstWhere((o) => o.id == id);
      if (order != null) {
        final updatedOrder = order.copyWith(
          paymentStatus: paymentStatus,
          paymentDate: DateTime.now(),
          paymentReference: paymentReference,
        );
        await updatePurchaseOrder(updatedOrder);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> _refreshPurchaseOrders() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchPurchaseOrders());
  }

  List<PurchaseOrder> getPendingOrders() {
    return state.value?.where((order) => order.status == 'pending').toList() ?? [];
  }

  List<PurchaseOrder> getOrdersBySupplier(int supplierId) {
    return state.value
            ?.where((order) => order.supplier.id == supplierId)
            .toList() ??
        [];
  }

  List<PurchaseOrder> getOrdersByDateRange(DateTime start, DateTime end) {
    return state.value?.where((order) {
          return order.orderDate.isAfter(start) && order.orderDate.isBefore(end);
        }).toList() ??
        [];
  }
}