import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(FirebaseAnalytics.instance);
});

class AnalyticsService {
  final FirebaseAnalytics _analytics;

  AnalyticsService(this._analytics);

  // Track screen view
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  // Track bill creation
  Future<void> logBillCreated(String billType, double amount) async {
    await _analytics.logEvent(
      name: 'bill_created',
      parameters: {
        'bill_type': billType,
        'amount': amount,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  // Calculate sales analytics
  Map<String, dynamic> calculateSalesAnalytics(List<Map<String, dynamic>> sales) {
    if (sales.isEmpty) return {};

    // Total revenue
    final totalRevenue = sales.fold<double>(
      0,
      (sum, sale) => sum + (sale['amount'] as double),
    );

    // Average transaction value
    final avgTransactionValue = totalRevenue / sales.length;

    // Sales by day
    final salesByDay = groupBy(
      sales,
      (sale) => DateTime.parse(sale['date'] as String).day,
    );

    // Daily sales data for charts
    final dailySalesData = salesByDay.entries.map((entry) {
      final dayTotal = entry.value.fold<double>(
        0,
        (sum, sale) => sum + (sale['amount'] as double),
      );
      return FlSpot(entry.key.toDouble(), dayTotal);
    }).toList();

    return {
      'totalRevenue': totalRevenue,
      'avgTransactionValue': avgTransactionValue,
      'dailySalesData': dailySalesData,
      'totalTransactions': sales.length,
    };
  }

  // Calculate inventory analytics
  Map<String, dynamic> calculateInventoryAnalytics(List<Map<String, dynamic>> inventory) {
    if (inventory.isEmpty) return {};

    // Total items
    final totalItems = inventory.fold<int>(
      0,
      (sum, item) => sum + (item['quantity'] as int),
    );

    // Low stock items
    final lowStockItems = inventory.where((item) {
      final quantity = item['quantity'] as int;
      final minQuantity = item['minQuantity'] as int;
      return quantity <= minQuantity;
    }).toList();

    // Items by category
    final itemsByCategory = groupBy(
      inventory,
      (item) => item['category'] as String,
    );

    // Category distribution data for charts
    final categoryData = itemsByCategory.entries.map((entry) {
      final categoryTotal = entry.value.length;
      return {
        'category': entry.key,
        'count': categoryTotal,
      };
    }).toList();

    return {
      'totalItems': totalItems,
      'lowStockCount': lowStockItems.length,
      'lowStockItems': lowStockItems,
      'categoryDistribution': categoryData,
    };
  }

  // Calculate supplier analytics
  Map<String, dynamic> calculateSupplierAnalytics(List<Map<String, dynamic>> orders) {
    if (orders.isEmpty) return {};

    // Orders by supplier
    final ordersBySupplier = groupBy(
      orders,
      (order) => order['supplierId'] as String,
    );

    // Supplier performance
    final supplierPerformance = ordersBySupplier.entries.map((entry) {
      final supplierOrders = entry.value;
      final totalOrders = supplierOrders.length;
      final totalAmount = supplierOrders.fold<double>(
        0,
        (sum, order) => sum + (order['amount'] as double),
      );
      final onTimeDeliveries = supplierOrders.where(
        (order) => order['deliveredOnTime'] == true,
      ).length;

      return {
        'supplierId': entry.key,
        'totalOrders': totalOrders,
        'totalAmount': totalAmount,
        'onTimeDeliveryRate': onTimeDeliveries / totalOrders,
      };
    }).toList();

    return {
      'supplierPerformance': supplierPerformance,
      'totalSuppliers': ordersBySupplier.length,
    };
  }

  // Calculate customer analytics
  Map<String, dynamic> calculateCustomerAnalytics(List<Map<String, dynamic>> customers) {
    if (customers.isEmpty) return {};

    // Customer loyalty distribution
    final loyaltyDistribution = groupBy(
      customers,
      (customer) {
        final points = customer['loyaltyPoints'] as int;
        if (points < 100) return 'Bronze';
        if (points < 500) return 'Silver';
        return 'Gold';
      },
    );

    // Customer visit frequency
    final visitFrequency = customers.map((customer) {
      final lastVisit = DateTime.parse(customer['lastVisit'] as String);
      final daysSinceLastVisit = DateTime.now().difference(lastVisit).inDays;
      return {
        'customerId': customer['id'],
        'daysSinceLastVisit': daysSinceLastVisit,
      };
    }).toList();

    return {
      'loyaltyDistribution': loyaltyDistribution,
      'visitFrequency': visitFrequency,
      'totalCustomers': customers.length,
    };
  }

  // Track inventory changes
  Future<void> logInventoryChange(String action, String medicineId, int quantity) async {
    await _analytics.logEvent(
      name: 'inventory_change',
      parameters: {
        'action': action,
        'medicine_id': medicineId,
        'quantity': quantity,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
}