class CollectionModel {
  final String id;
  final String userId;
  final String name;
  final String description;
  final List<String> artworkIds;
  final DateTime createdAt;

  CollectionModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description = '',
    required this.artworkIds,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'artworkIds': artworkIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      artworkIds: List<String>.from(json['artworkIds'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  CollectionModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    List<String>? artworkIds,
    DateTime? createdAt,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      artworkIds: artworkIds ?? this.artworkIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
