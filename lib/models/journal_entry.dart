class JournalEntry {
  final String id;
  final String tripId;
  final String title;
  final String location;
  final String description;
  final DateTime date;
  final String mood;

  JournalEntry({
    required this.id,
    required this.tripId,
    required this.title,
    required this.location,
    required this.description,
    required this.date,
    required this.mood,
  });

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'title': title,
      'location': location,
      'description': description,
      'date': date.toIso8601String(),
      'mood': mood,
    };
  }

  factory JournalEntry.fromMap(String id, Map<String, dynamic> map) {
    return JournalEntry(
      id: id,
      tripId: map['tripId'] as String,
      title: map['title'] as String,
      location: map['location'] as String,
      description: map['description'] as String,
      date: DateTime.parse(map['date'] as String),
      mood: map['mood'] as String,
    );
  }
}
