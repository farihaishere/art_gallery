class ArtworkModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String artistId;
  final String artistName;
  final String artistProfilePicture;
  final String category;
  final List<String> tags;
  final bool isForSale;
  final double price;
  final int likesCount;
  final int viewsCount;
  final DateTime createdAt;

  ArtworkModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.artistId,
    required this.artistName,
    required this.artistProfilePicture,
    required this.category,
    required this.tags,
    required this.isForSale,
    required this.price,
    this.likesCount = 0,
    this.viewsCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'artistId': artistId,
      'artistName': artistName,
      'artistProfilePicture': artistProfilePicture,
      'category': category,
      'tags': tags,
      'isForSale': isForSale,
      'price': price,
      'likesCount': likesCount,
      'viewsCount': viewsCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ArtworkModel.fromJson(Map<String, dynamic> json) {
    return ArtworkModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      artistId: json['artistId'] ?? '',
      artistName: json['artistName'] ?? '',
      artistProfilePicture: json['artistProfilePicture'] ?? '',
      category: json['category'] ?? 'Digital Art',
      tags: List<String>.from(json['tags'] ?? []),
      isForSale: json['isForSale'] ?? false,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      likesCount: json['likesCount'] ?? 0,
      viewsCount: json['viewsCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  ArtworkModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? artistId,
    String? artistName,
    String? artistProfilePicture,
    String? category,
    List<String>? tags,
    bool? isForSale,
    double? price,
    int? likesCount,
    int? viewsCount,
    DateTime? createdAt,
  }) {
    return ArtworkModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      artistId: artistId ?? this.artistId,
      artistName: artistName ?? this.artistName,
      artistProfilePicture: artistProfilePicture ?? this.artistProfilePicture,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      isForSale: isForSale ?? this.isForSale,
      price: price ?? this.price,
      likesCount: likesCount ?? this.likesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
