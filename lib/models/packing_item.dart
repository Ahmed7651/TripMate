class PackingItem {
  final String id;
  final String tripId;
  final String name;
  final String category;
  final int quantity;
  final bool isPacked;

  PackingItem({
    required this.id,
    required this.tripId,
    required this.name,
    required this.category,
    required this.quantity,
    this.isPacked = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'name': name,
      'category': category,
      'quantity': quantity,
      'isPacked': isPacked,
    };
  }

  factory PackingItem.fromMap(String id, Map<String, dynamic> map) {
    return PackingItem(
      id: id,
      tripId: map['tripId'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      quantity: map['quantity'] as int,
      isPacked: map['isPacked'] as bool? ?? false,
    );
  }
}
