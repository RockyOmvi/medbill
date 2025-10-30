import 'package:sqflite/sqflite.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/features/inventory/models/purchase_order.dart';
import 'package:medbill/features/inventory/repositories/medicine_repository.dart';
import 'package:medbill/features/inventory/repositories/supplier_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'purchase_order_repository.g.dart';

@Riverpod(keepAlive: true)
PurchaseOrderRepository purchaseOrderRepository(Ref ref) {
  final dbService = DatabaseService();
  final medicineRepo = ref.watch(medicineRepositoryProvider);
  final supplierRepo = ref.watch(supplierRepositoryProvider);
  return PurchaseOrderRepository(dbService, medicineRepo, supplierRepo);
}

class PurchaseOrderRepository {
  final DatabaseService _dbService;
  final MedicineRepository _medicineRepo;
  final SupplierRepository _supplierRepo;
  final String ordersTable = 'purchase_orders';
  final String itemsTable = 'purchase_order_items';

  PurchaseOrderRepository(this._dbService, this._medicineRepo, this._supplierRepo);

  Future<List<PurchaseOrder>> getAllPurchaseOrders() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> orderMaps = await db.query(ordersTable);
    return Future.wait(orderMaps.map((map) => _buildPurchaseOrder(map)));
  }

  Future<PurchaseOrder?> getPurchaseOrderById(int id) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ordersTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return _buildPurchaseOrder(maps.first);
  }

  Future<int> addPurchaseOrder(PurchaseOrder order) async {
    final db = await _dbService.database;
    final orderId = await db.insert(ordersTable, {
      'order_date': order.orderDate.toIso8601String(),
      'supplier_id': order.supplier.id,
      'total_amount': order.totalAmount,
      'invoice_number': order.invoiceNumber,
      'delivery_date': order.deliveryDate?.toIso8601String(),
      'status': order.status,
      'notes': order.notes,
      'payment_terms': order.paymentTerms,
      'payment_status': order.paymentStatus,
      'payment_date': order.paymentDate?.toIso8601String(),
      'payment_reference': order.paymentReference,
    });

    // Insert order items
    for (final item in order.items) {
      await db.insert(itemsTable, {
        'order_id': orderId,
        'medicine_id': item.medicine.id,
        'quantity': item.quantity,
        'unit_price': item.unitPrice,
        'total_price': item.totalPrice,
        'batch_number': item.batchNumber,
        'expiry_date': item.expiryDate?.toIso8601String(),
        'manufacture_date': item.manufactureDate?.toIso8601String(),
        'mrp': item.mrp,
        'discount': item.discount,
        'notes': item.notes,
      });
    }

    return orderId;
  }

  Future<void> updatePurchaseOrder(PurchaseOrder order) async {
    final db = await _dbService.database;
    await db.transaction((txn) async {
      // Update order details
      await txn.update(
        ordersTable,
        {
          'order_date': order.orderDate.toIso8601String(),
          'supplier_id': order.supplier.id,
          'total_amount': order.totalAmount,
          'invoice_number': order.invoiceNumber,
          'delivery_date': order.deliveryDate?.toIso8601String(),
          'status': order.status,
          'notes': order.notes,
          'payment_terms': order.paymentTerms,
          'payment_status': order.paymentStatus,
          'payment_date': order.paymentDate?.toIso8601String(),
          'payment_reference': order.paymentReference,
        },
        where: 'id = ?',
        whereArgs: [order.id],
      );

      // Delete existing items
      await txn.delete(
        itemsTable,
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      // Insert updated items
      for (final item in order.items) {
        await txn.insert(itemsTable, {
          'order_id': order.id,
          'medicine_id': item.medicine.id,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'total_price': item.totalPrice,
          'batch_number': item.batchNumber,
          'expiry_date': item.expiryDate?.toIso8601String(),
          'manufacture_date': item.manufactureDate?.toIso8601String(),
          'mrp': item.mrp,
          'discount': item.discount,
          'notes': item.notes,
        });
      }
    });
  }

  Future<void> deletePurchaseOrder(int id) async {
    final db = await _dbService.database;
    await db.transaction((txn) async {
      await txn.delete(
        itemsTable,
        where: 'order_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        ordersTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<PurchaseOrder>> getOrdersBySupplier(int supplierId) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ordersTable,
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
    );
    return Future.wait(maps.map((map) => _buildPurchaseOrder(map)));
  }

  Future<List<PurchaseOrder>> getOrdersByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ordersTable,
      where: 'order_date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
    );
    return Future.wait(maps.map((map) => _buildPurchaseOrder(map)));
  }

  Future<PurchaseOrder> _buildPurchaseOrder(Map<String, dynamic> orderMap) async {
    // Get supplier
    final supplier = await _supplierRepo.getSupplierById(orderMap['supplier_id']);
    if (supplier == null) {
      throw Exception('Supplier not found');
    }

    // Get order items
    final db = await _dbService.database;
    final List<Map<String, dynamic>> itemMaps = await db.query(
      itemsTable,
      where: 'order_id = ?',
      whereArgs: [orderMap['id']],
    );

    final items = await Future.wait(
      itemMaps.map((itemMap) async {
        final medicine = await _medicineRepo.getMedicineById(itemMap['medicine_id']);
        if (medicine == null) {
          throw Exception('Medicine not found');
        }

        return PurchaseOrderItem(
          medicine: medicine,
          quantity: itemMap['quantity'],
          unitPrice: itemMap['unit_price'],
          totalPrice: itemMap['total_price'],
          batchNumber: itemMap['batch_number'],
          expiryDate: itemMap['expiry_date'] != null
              ? DateTime.parse(itemMap['expiry_date'])
              : null,
          manufactureDate: itemMap['manufacture_date'] != null
              ? DateTime.parse(itemMap['manufacture_date'])
              : null,
          mrp: itemMap['mrp'],
          discount: itemMap['discount'],
          notes: itemMap['notes'],
        );
      }),
    );

    return PurchaseOrder(
      id: orderMap['id'],
      orderDate: DateTime.parse(orderMap['order_date']),
      supplier: supplier,
      items: items,
      totalAmount: orderMap['total_amount'],
      invoiceNumber: orderMap['invoice_number'],
      deliveryDate: orderMap['delivery_date'] != null
          ? DateTime.parse(orderMap['delivery_date'])
          : null,
      status: orderMap['status'],
      notes: orderMap['notes'],
      paymentTerms: orderMap['payment_terms'],
      paymentStatus: orderMap['payment_status'],
      paymentDate: orderMap['payment_date'] != null
          ? DateTime.parse(orderMap['payment_date'])
          : null,
      paymentReference: orderMap['payment_reference'],
    );
  }

  Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $ordersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_date TEXT NOT NULL,
        supplier_id INTEGER NOT NULL,
        total_amount REAL NOT NULL,
        invoice_number TEXT,
        delivery_date TEXT,
        status TEXT NOT NULL,
        notes TEXT,
        payment_terms TEXT,
        payment_status TEXT,
        payment_date TEXT,
        payment_reference TEXT,
        FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $itemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        medicine_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        total_price REAL NOT NULL,
        batch_number TEXT,
        expiry_date TEXT,
        manufacture_date TEXT,
        mrp REAL,
        discount REAL,
        notes TEXT,
        FOREIGN KEY (order_id) REFERENCES $ordersTable (id),
        FOREIGN KEY (medicine_id) REFERENCES medicines (id)
      )
    ''');

    // Create indices for frequently queried columns
    await db.execute('CREATE INDEX idx_order_date ON $ordersTable (order_date)');
    await db.execute('CREATE INDEX idx_supplier_id ON $ordersTable (supplier_id)');
    await db.execute('CREATE INDEX idx_status ON $ordersTable (status)');
  }
}