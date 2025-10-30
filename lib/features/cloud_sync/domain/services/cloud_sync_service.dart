import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:sqflite/sqflite.dart';
import 'package:medbill/core/services/settings_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/shared/presentation/providers/settings_provider.dart';

final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return CloudSyncService(
    FirebaseStorage.instance,
    FirebaseFirestore.instance,
    settingsService,
  );
});

class CloudSyncService {
  final FirebaseStorage _storage;
  final FirebaseFirestore _firestore;
  final SettingsService _settings;

  CloudSyncService(this._storage, this._firestore, this._settings);

  Future<void> backupDatabase() async {
    final dbPath = await getDatabasesPath();
    final dbFile = File('$dbPath/medbill.db');

    // Upload to Firebase Storage
    final ref = _storage.ref('backups/${DateTime.now().toIso8601String()}.db');
    await ref.putFile(dbFile);

    // Update backup metadata in Firestore
    await _firestore.collection('backups').add({
      'timestamp': FieldValue.serverTimestamp(),
      'size': await dbFile.length(),
      'path': ref.fullPath,
    });
  }

  Future<void> restoreFromBackup(String backupId) async {
    // Get backup metadata
    final backup = await _firestore.collection('backups').doc(backupId).get();
    final path = backup.data()?['path'] as String;

    // Download from Firebase Storage
    final ref = _storage.ref(path);
    final dbPath = await getDatabasesPath();
    final tempFile = File('$dbPath/temp.db');
    
    await ref.writeToFile(tempFile);

    // Verify database integrity
    if (await _verifyDatabaseIntegrity(tempFile)) {
      final dbFile = File('$dbPath/medbill.db');
      await tempFile.rename(dbFile.path);
    } else {
      await tempFile.delete();
      throw Exception('Database integrity check failed');
    }
  }

  Future<bool> _verifyDatabaseIntegrity(File dbFile) async {
    try {
      final db = await openDatabase(dbFile.path, readOnly: true);
      await db.query('sqlite_master');
      await db.close();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> listBackups() async {
    final snapshots = await _firestore
        .collection('backups')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshots.docs
        .map((doc) => {
              'id': doc.id,
              'timestamp': (doc.data()['timestamp'] as Timestamp).toDate(),
              'size': doc.data()['size'],
              'path': doc.data()['path'],
            })
        .toList();
  }

  // Automatic periodic backup
  Stream<void> startAutoBackup({Duration frequency = const Duration(days: 1)}) async* {
    while (true) {
      try {
        await backupDatabase();
        yield null;
      } catch (e) {
        // Log error but continue
        debugPrint('Auto backup failed: $e');
      }
      await Future.delayed(frequency);
    }
  }

  // Cross-device sync
  Future<void> syncWithDevices() async {
    final deviceId = await _settings.getDeviceId();
    final lastSync = await _settings.getLastSyncTimestamp();

    // Get changes since last sync
    final changes = await _firestore
        .collection('changes')
        .where('timestamp', isGreaterThan: lastSync)
        .where('deviceId', isNotEqualTo: deviceId)
        .orderBy('timestamp')
        .get();

    // Apply changes to local database
    for (var change in changes.docs) {
      await _applyChange(change.data());
    }

    // Update last sync timestamp
    await _settings.setLastSyncTimestamp(DateTime.now());
  }

  Future<void> _applyChange(Map<String, dynamic> change) async {
    final dbPath = await getDatabasesPath();
    final db = await openDatabase('$dbPath/medbill.db');
    await db.transaction((txn) async {
      final operation = change['operation'];
      final table = change['table'];
      final data = change['data'];

      switch (operation) {
        case 'insert':
          await txn.insert(table, data);
          break;
        case 'update':
          await txn.update(table, data,
              where: 'id = ?', whereArgs: [data['id']]);
          break;
        case 'delete':
          await txn.delete(table, where: 'id = ?', whereArgs: [data['id']]);
          break;
      }
    });
    await db.close();
  }

  // Data Export
  Future<File> exportToExcel() async {
    final excel = Excel.createExcel();
    
    // Get database instance
    final dbPath = await getDatabasesPath();
    final db = await openDatabase('$dbPath/medbill.db');
    
    try {
      // Export Bills
      final bills = await db.query('bills');
      _createSheet(excel, 'Bills', bills);

      // Export Medicines
      final medicines = await db.query('medicines');
      _createSheet(excel, 'Medicines', medicines);

      // Export Purchase Orders
      final purchaseOrders = await db.query('purchase_orders');
      _createSheet(excel, 'Purchase Orders', purchaseOrders);

      // Export Suppliers
      final suppliers = await db.query('suppliers');
      _createSheet(excel, 'Suppliers', suppliers);

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/medbill_export_${DateTime.now().toIso8601String()}.xlsx');
      final bytes = excel.encode();
      if (bytes != null) {
        await file.writeAsBytes(bytes);
      }
      
      return file;
    } finally {
      await db.close();
    }
  }

  void _createSheet(Excel excel, String name, List<Map<String, dynamic>> data) {
    if (data.isEmpty) return;
    
    final sheet = excel[name];
    
    // Add headers
    final headers = data.first.keys.map((key) => TextCellValue(key)).toList();
    sheet.appendRow(headers);


    // Add data rows
    for (var row in data) {
       sheet.appendRow(row.values.map((value) => TextCellValue(value.toString())).toList());
    }
  }

  // Remote Access API
  Future<String> generateAccessToken() async {
    final random = Random.secure();
    final tokenBytes = List<int>.generate(32, (i) => random.nextInt(256));
    final token = base64Url.encode(tokenBytes);
    final expiresAt = DateTime.now().add(const Duration(days: 7));

    // Store token in Firestore with expiration
    await _firestore.collection('access_tokens').doc(token).set({
      'token': token,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'deviceId': await _settings.getDeviceId(),
      'isRevoked': false,
    });

    return token;
  }

  Future<void> revokeAccessToken(String token) async {
    // Validate token exists
    final tokenDoc = await _firestore.collection('access_tokens').doc(token).get();
    if (!tokenDoc.exists) {
      throw Exception('Invalid token');
    }

    // Mark token as revoked
    await _firestore.collection('access_tokens').doc(token).update({
      'isRevoked': true,
      'revokedAt': FieldValue.serverTimestamp(),
    });
  }
}