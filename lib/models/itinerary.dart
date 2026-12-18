class Itinerary {
  final String id;
  final String tripId;
  final String activity;
  final String location;
  final DateTime date;
  final String time;
  final String notes;

  Itinerary({
    required this.id,
    required this.tripId,
    required this.activity,
    required this.location,
    required this.date,
    required this.time,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'activity': activity,
      'location': location,
      'date': date.toIso8601String(),
      'time': time,
      'notes': notes,
    };
  }

  factory Itinerary.fromMap(String id, Map<String, dynamic> map) {
    return Itinerary(
      id: id,
      tripId: map['tripId'] as String,
      activity: map['activity'] as String,
      location: map['location'] as String,
      date: DateTime.parse(map['date'] as String),
      time: map['time'] as String,
      notes: map['notes'] as String? ?? '',
    );
  }
}