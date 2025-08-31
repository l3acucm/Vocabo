class FlashcardSet {
  final int? id;
  final String name;
  final String? description;
  final int folderId;
  final DateTime createdAt;

  FlashcardSet({
    this.id,
    required this.name,
    this.description,
    required this.folderId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'folder_id': folderId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FlashcardSet.fromMap(Map<String, dynamic> map) {
    return FlashcardSet(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      folderId: map['folder_id'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  FlashcardSet copyWith({
    int? id,
    String? name,
    String? description,
    int? folderId,
    DateTime? createdAt,
  }) {
    return FlashcardSet(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      folderId: folderId ?? this.folderId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}