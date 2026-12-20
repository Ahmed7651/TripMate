import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip.dart';
import '../services/firestore_service.dart';

class TripRepository {
  final FirestoreService _service;

  TripRepository(this._service);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchTrips() {
    return _service.watch(FirestoreService.trips);
  }

  Future<void> saveTrip(Trip trip) {
    return _service.save(
      FirestoreService.trips,
      trip.id,
      trip.toMap(),
    );
  }

  Future<void> deleteTrip(String id) async {
    final collections = [
      FirestoreService.itineraries,
      FirestoreService.expenses,
      FirestoreService.packingItems,
      FirestoreService.journalEntries,
    ];

    final references =
    <DocumentReference<Map<String, dynamic>>>[];

    for (final name in collections) {
      final snapshot = await _service
          .collection(name)
          .where('tripId', isEqualTo: id)
          .get(const GetOptions(source: Source.server));

      references.addAll(
        snapshot.docs.map((doc) => doc.reference),
      );
    }

    if (references.length >= 500) {
      throw StateError('Too many linked records to delete at once');
    }

    final batch = FirebaseFirestore.instance.batch();

    for (final reference in references) {
      batch.delete(reference);
    }

    batch.delete(
      _service.collection(FirestoreService.trips).doc(id),
    );

    await batch.commit();
  }
}
