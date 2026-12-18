import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/models/trip.dart';

void main() {
  test('Trip data is correctly converted and restored', () {
    final trip = Trip(
      id: '1',
      title: 'Weekend Trip',
      destination: 'Ella',
      startDate: DateTime(2027, 1, 10),
      endDate: DateTime(2027, 1, 12),
      budget: 25000,
    );

    final restored = Trip.fromMap(trip.id, trip.toMap());

    expect(restored.id, trip.id);
    expect(restored.title, trip.title);
    expect(restored.destination, trip.destination);
    expect(restored.startDate, trip.startDate);
    expect(restored.endDate, trip.endDate);
    expect(restored.budget, trip.budget);
  });
}
