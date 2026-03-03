class Favorite {
  final int id;
  final String itemType; // 'hymn' or 'bible'
  final int itemId;
  final DateTime addedDate;

  Favorite({
    required this.id,
    required this.itemType,
    required this.itemId,
    required this.addedDate,
  });

  factory Favorite.fromMap(Map<String, dynamic> map) {
    return Favorite(
      id: map['id'],
      itemType: map['itemType'],
      itemId: map['itemId'],
      addedDate: DateTime.parse(map['addedDate']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemType': itemType,
      'itemId': itemId,
      'addedDate': addedDate.toIso8601String(),
    };
  }
}