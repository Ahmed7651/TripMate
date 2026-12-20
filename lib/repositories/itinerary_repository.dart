import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/itinerary.dart';
import '../services/firestore_service.dart';

class ItineraryRepository {
  final FirestoreService _service;

  ItineraryRepository(this._service);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchItineraries() {
    return _service.watch(FirestoreService.itineraries);
  }

  Future<void> saveItinerary(Itinerary item) {
    return _service.save(
      FirestoreService.itineraries,
      item.id,
      item.toMap(),
    );
  }

  Future<void> deleteItinerary(String id) {
    return _service.delete(FirestoreService.itineraries, id);
  }
}
