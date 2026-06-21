import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/record.dart';
import 'log_service.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'turkish_words';

  Stream<List<Record>> getRecords({String? language}) {
    Query query = _firestore.collection(collectionName);
    if (language != null && language.isNotEmpty) query = query.where('language', isEqualTo: language);
    return query.snapshots().map((snapshot) {
      try {
        return snapshot.docs.map((doc) {
          final data = doc.data();   // Object? geliyor artık
          if (data is Map<String, dynamic>) {
            return Record.fromFirestore(data, doc.id);
          }
          return Record(); // boş kayıt
        }).toList();
      } catch (e) {
        debugPrint('getRecords parse hatası: $e');
        return <Record>[];
      }
    });
  }

  Future<String> addRecord(Record record, {LogService? logService}) async {
    try {
      final docRef = await _firestore.collection(collectionName).add(record.toFirestore());
      logService?.info('Kayıt eklendi', details: 'Başlık: ${record.title}');
      return docRef.id;
    } catch (e, stack) {
      logService?.error('Kayıt eklenemedi', details: record.title, error: e, stackTrace: stack);
      rethrow;
    }
  }

  Future<void> updateRecord(Record record, {LogService? logService}) async {
    if (record.sync.firebaseId.isEmpty) throw Exception('Belge ID yok');
    try {
      await _firestore.collection(collectionName).doc(record.sync.firebaseId).update(record.toFirestore());
      logService?.info('Kayıt güncellendi', details: 'Başlık: ${record.title}');
    } catch (e, stack) {
      logService?.error('Kayıt güncellenemedi', details: record.title, error: e, stackTrace: stack);
      rethrow;
    }
  }

  Future<void> deleteRecord(String firebaseId, {LogService? logService}) async {
    try {
      await _firestore.collection(collectionName).doc(firebaseId).delete();
      logService?.info('Kayıt silindi', details: 'ID: $firebaseId');
    } catch (e, stack) {
      logService?.error('Kayıt silinemedi', details: firebaseId, error: e, stackTrace: stack);
      rethrow;
    }
  }

  Future<Record?> getRecordById(String firebaseId, {LogService? logService}) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(firebaseId).get();
      if (doc.exists) {
        final data = doc.data();   // Object?
        if (data is Map<String, dynamic>) {
          return Record.fromFirestore(data, doc.id);
        }
      }
      return null;
    } catch (e, stack) {
      logService?.error('Kayıt getirilemedi', details: firebaseId, error: e, stackTrace: stack);
      return null;
    }
  }
}