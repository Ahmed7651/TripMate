import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String userId;

  FirestoreService({required this.userId});

  static const trips = 'trips';
  static const itineraries = 'itineraries';
  static const expenses = 'expenses';
  static const packingItems = 'packing_items';
  static const journalEntries = 'journal_entries';

  CollectionReference<Map<String, dynamic>> collection(
      String name,
      ) {
    return _db
        .collection('users')
        .doc(userId)
        .collection(name);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watch(
      String name,
      ) {
    return collection(name).snapshots(
      includeMetadataChanges: true,
    );
  }

  Future<void> save(
      String name,
      String id,
      Map<String, dynamic> data,
      ) async {
    final reference = id.isEmpty
        ? collection(name).doc()
        : collection(name).doc(id);

    await reference.set(data);
  }

  Future<void> delete(
      String name,
      String id,
      ) async {
    await collection(name).doc(id).delete();
  }
}
