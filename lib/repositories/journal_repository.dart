import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_entry.dart';
import '../services/firestore_service.dart';

class JournalRepository {
  final FirestoreService _service;

  JournalRepository(this._service);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchEntries() {
    return _service.watch(FirestoreService.journalEntries);
  }

  Future<void> saveEntry(JournalEntry entry) {
    return _service.save(
      FirestoreService.journalEntries,
      entry.id,
      entry.toMap(),
    );
  }

  Future<void> deleteEntry(String id) {
    return _service.delete(FirestoreService.journalEntries, id);
  }
}
