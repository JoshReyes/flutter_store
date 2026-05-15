class Book {
  final String id;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String author;

  Book({
    required this.id,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.author,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      title: json['title'] as String,
      author: json['author'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'title': title,
      'author': author,
    };
  }
}
