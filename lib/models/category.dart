class Category {
  final int id;
  final String name;
  final String? description;

  Category({
    required this.id,
    required this.name,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description, // Firestore handles null values correctly
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
    );
  }
}