class AnalyticsData {
  final Map<String, dynamic> salesAnalytics;
  final Map<String, dynamic> inventoryAnalytics;
  final Map<String, dynamic> supplierAnalytics;
  final Map<String, dynamic> customerAnalytics;

  AnalyticsData({
    required this.salesAnalytics,
    required this.inventoryAnalytics,
    required this.supplierAnalytics,
    required this.customerAnalytics,
  });

  Map<String, dynamic> toJson() {
    return {
      'sales_analytics': salesAnalytics,
      'inventory_analytics': inventoryAnalytics,
      'supplier_analytics': supplierAnalytics,
      'customer_analytics': customerAnalytics,
    };
  }

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    return AnalyticsData(
      salesAnalytics: json['sales_analytics'] as Map<String, dynamic>,
      inventoryAnalytics: json['inventory_analytics'] as Map<String, dynamic>,
      supplierAnalytics: json['supplier_analytics'] as Map<String, dynamic>,
      customerAnalytics: json['customer_analytics'] as Map<String, dynamic>,
    );
  }

  // Helper getters for common metrics
  double get totalRevenue => salesAnalytics['totalRevenue'] as double? ?? 0.0;
  double get avgTransactionValue => salesAnalytics['avgTransactionValue'] as double? ?? 0.0;
  int get totalTransactions => salesAnalytics['totalTransactions'] as int? ?? 0;
  
  int get totalInventoryItems => inventoryAnalytics['totalItems'] as int? ?? 0;
  int get lowStockItems => inventoryAnalytics['lowStockCount'] as int? ?? 0;
  List<Map<String, dynamic>> get categoryDistribution =>
      (inventoryAnalytics['categoryDistribution'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
  
  int get totalSuppliers => supplierAnalytics['totalSuppliers'] as int? ?? 0;
  List<Map<String, dynamic>> get supplierPerformance =>
      (supplierAnalytics['supplierPerformance'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
  
  Map<String, List<dynamic>> get loyaltyDistribution =>
      (customerAnalytics['loyaltyDistribution'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, value as List<dynamic>));
  List<Map<String, dynamic>> get visitFrequency =>
      (customerAnalytics['visitFrequency'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
}