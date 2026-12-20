import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/packing_item.dart';
import '../services/firestore_service.dart';

class PackingRepository {
  final FirestoreService _service;

  PackingRepository(this._service);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchItems() {
    return _service.watch(FirestoreService.packingItems);
  }

  Future<void> saveItem(PackingItem item) {
    return _service.save(
      FirestoreService.packingItems,
      item.id,
      item.toMap(),
    );
  }

  Future<void> deleteItem(String id) {
    return _service.delete(FirestoreService.packingItems, id);
  }
}
