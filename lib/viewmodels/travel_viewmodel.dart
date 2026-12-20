import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip.dart';
import '../models/itinerary.dart';
import '../models/expense.dart';
import '../models/packing_item.dart';
import '../models/journal_entry.dart';

import '../services/firestore_service.dart';

import '../repositories/trip_repository.dart';
import '../repositories/itinerary_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/packing_repository.dart';
import '../repositories/journal_repository.dart';

class TravelViewModel extends ChangeNotifier {
  late final TripRepository _tripRepository;
  late final ItineraryRepository _itineraryRepository;
  late final ExpenseRepository _expenseRepository;
  late final PackingRepository _packingRepository;
  late final JournalRepository _journalRepository;

  List<Trip> trips = [];
  List<Itinerary> itineraries = [];
  List<Expense> expenses = [];
  List<PackingItem> packingItems = [];
  List<JournalEntry> journalEntries = [];

  String? _selectedTripId;
  String? error;

  final Map<String, SnapshotMetadata> _metadata = {};
  final Set<String> _loaded = {};

  final List<
      StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _subscriptions = [];

  bool _disposed = false;

  TravelViewModel(String userId) {
    final service = FirestoreService(userId: userId);

    _tripRepository = TripRepository(service);
    _itineraryRepository = ItineraryRepository(service);
    _expenseRepository = ExpenseRepository(service);
    _packingRepository = PackingRepository(service);
    _journalRepository = JournalRepository(service);

    _loadData();
  }

  bool get isLoading => _loaded.length < 5;

  bool get isFromCache =>
      _metadata.values.any((item) => item.isFromCache);

  bool get hasPendingWrites =>
      _metadata.values.any((item) => item.hasPendingWrites);

  Trip? get selectedTrip {
    for (final trip in trips) {
      if (trip.id == _selectedTripId) {
        return trip;
      }
    }

    return trips.isEmpty ? null : trips.first;
  }

  double get totalSpent {
    final tripIds = trips.map((trip) => trip.id).toSet();

    return expenses
        .where((expense) => tripIds.contains(expense.tripId))
        .fold<double>(
      0,
          (total, expense) => total + expense.amount,
    );
  }

  void selectTrip(Trip trip) {
    _selectedTripId = trip.id;
    notifyListeners();
  }

  void _loadData() {
    _listen<Trip>(
      'trips',
      _tripRepository.watchTrips(),
      Trip.fromMap,
          (records) => trips = records,
    );

    _listen<Itinerary>(
      'itineraries',
      _itineraryRepository.watchItineraries(),
      Itinerary.fromMap,
          (records) => itineraries = records,
    );

    _listen<Expense>(
      'expenses',
      _expenseRepository.watchExpenses(),
      Expense.fromMap,
          (records) => expenses = records,
    );

    _listen<PackingItem>(
      'packing',
      _packingRepository.watchItems(),
      PackingItem.fromMap,
          (records) => packingItems = records,
    );

    _listen<JournalEntry>(
      'journal',
      _journalRepository.watchEntries(),
      JournalEntry.fromMap,
          (records) => journalEntries = records,
    );
  }

  void _listen<T>(
      String key,
      Stream<QuerySnapshot<Map<String, dynamic>>> stream,
      T Function(String, Map<String, dynamic>) fromMap,
      void Function(List<T>) update,
      ) {
    final subscription = stream.listen(
          (snapshot) {
        if (_disposed) return;

        try {
          final records = snapshot.docs
              .map((doc) => fromMap(doc.id, doc.data()))
              .toList();

          update(records);

          _metadata[key] = snapshot.metadata;
        } catch (_) {
          error = 'Unable to process $key records';
        }

        _loaded.add(key);
        notifyListeners();
      },
      onError: (Object exception) {
        if (_disposed) return;

        error = 'Unable to load $key records';
        _loaded.add(key);
        notifyListeners();
      },
    );

    _subscriptions.add(subscription);
  }

  Future<void> saveTrip(Trip trip) {
    return _tripRepository.saveTrip(trip);
  }

  Future<void> deleteTrip(String id) {
    return _tripRepository.deleteTrip(id);
  }

  Future<void> saveItinerary(Itinerary item) {
    return _itineraryRepository.saveItinerary(item);
  }

  Future<void> deleteItinerary(String id) {
    return _itineraryRepository.deleteItinerary(id);
  }

  Future<void> saveExpense(Expense expense) {
    return _expenseRepository.saveExpense(expense);
  }

  Future<void> deleteExpense(String id) {
    return _expenseRepository.deleteExpense(id);
  }

  Future<void> savePackingItem(PackingItem item) {
    return _packingRepository.saveItem(item);
  }

  Future<void> deletePackingItem(String id) {
    return _packingRepository.deleteItem(id);
  }

  Future<void> saveJournalEntry(JournalEntry entry) {
    return _journalRepository.saveEntry(entry);
  }

  Future<void> deleteJournalEntry(String id) {
    return _journalRepository.deleteEntry(id);
  }

  @override
  void dispose() {
    _disposed = true;

    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }

    super.dispose();
  }
}
