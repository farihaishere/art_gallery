class CommentModel {
  final String id;
  final String artworkId;
  final String userId;
  final String userName;
  final String userProfilePicture;
  final String content;
  final DateTime createdAt;
  final String? parentId; // null for top-level comments, contains parent id for replies
  final List<CommentModel> replies;

  CommentModel({
    required this.id,
    required this.artworkId,
    required this.userId,
    required this.userName,
    required this.userProfilePicture,
    required this.content,
    required this.createdAt,
    this.parentId,
    this.replies = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'artworkId': artworkId,
      'userId': userId,
      'userName': userName,
      'userProfilePicture': userProfilePicture,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'parentId': parentId,
      'replies': replies.map((r) => r.toJson()).toList(),
    };
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    var repliesList = json['replies'] as List? ?? [];
    return CommentModel(
      id: json['id'] ?? '',
      artworkId: json['artworkId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userProfilePicture: json['userProfilePicture'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      parentId: json['parentId'],
      replies: repliesList.map((r) => CommentModel.fromJson(r)).toList(),
    );
  }

  CommentModel copyWith({
    String? id,
    String? artworkId,
    String? userId,
    String? userName,
    String? userProfilePicture,
    String? content,
    DateTime? createdAt,
    String? parentId,
    List<CommentModel>? replies,
  }) {
    return CommentModel(
      id: id ?? this.id,
      artworkId: artworkId ?? this.artworkId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfilePicture: userProfilePicture ?? this.userProfilePicture,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      parentId: parentId ?? this.parentId,
      replies: replies ?? this.replies,
    );
  }
}
