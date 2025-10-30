import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/sync_status.dart';

class CloudService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // Singleton pattern
  static final CloudService _instance = CloudService._internal();
  factory CloudService() => _instance;
  CloudService._internal();

  // Upload file to cloud storage
  Future<String> uploadFile(File file, String path) async {
    try {
      final fileName = '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final ref = _storage.ref().child('$path/$fileName');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  // Sync data to cloud
  Future<void> syncData(String collection, Map<String, dynamic> data, String documentId) async {
    try {
      await _firestore.collection(collection).doc(documentId).set(
        {
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
          'syncedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to sync data: $e');
    }
  }

  // Get sync status
  Future<SyncStatus> getSyncStatus(String collection, String documentId) async {
    try {
      final doc = await _firestore.collection(collection).doc(documentId).get();
      if (!doc.exists) {
        return SyncStatus(
          isSynced: false,
          lastSyncTime: null,
          pendingChanges: true,
        );
      }

      final data = doc.data();
      return SyncStatus(
        isSynced: data?['syncedAt'] != null,
        lastSyncTime: data?['syncedAt']?.toDate(),
        pendingChanges: false,
      );
    } catch (e) {
      throw Exception('Failed to get sync status: $e');
    }
  }

  // Listen to remote changes
  Stream<QuerySnapshot> listenToCollection(String collection) {
    return _firestore.collection(collection)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // Batch sync multiple documents
  Future<void> batchSync(String collection, List<Map<String, dynamic>> documents) async {
    try {
      final batch = _firestore.batch();
      
      for (final doc in documents) {
        final docRef = _firestore.collection(collection).doc(doc['id'].toString());
        batch.set(docRef, {
          ...doc,
          'updatedAt': FieldValue.serverTimestamp(),
          'syncedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch sync: $e');
    }
  }

  // Delete cloud document
  Future<void> deleteDocument(String collection, String documentId) async {
    try {
      await _firestore.collection(collection).doc(documentId).delete();
    } catch (e) {
      throw Exception('Failed to delete document: $e');
    }
  }

  // Query documents with pagination
  Future<QuerySnapshot> queryDocuments(
    String collection, {
    int limit = 20,
    DocumentSnapshot? startAfter,
    List<Map<String, dynamic>>? filters,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      // Apply filters if provided
      if (filters != null) {
        for (final filter in filters) {
          query = query.where(
            filter['field'] as String,
            isEqualTo: filter['value'],
          );
        }
      }

      // Apply pagination
      query = query.orderBy('updatedAt', descending: true).limit(limit);
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      return await query.get();
    } catch (e) {
      throw Exception('Failed to query documents: $e');
    }
  }

  // Download file from cloud storage
  Future<File> downloadFile(String url, String localPath) async {
    try {
      final ref = _storage.refFromURL(url);
      final file = File(localPath);
      await ref.writeToFile(file);
      return file;
    } catch (e) {
      throw Exception('Failed to download file: $e');
    }
  }
}