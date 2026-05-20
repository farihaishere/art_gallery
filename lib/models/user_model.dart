class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'Artist' or 'Enthusiast'
  final String bio;
  final String profilePictureUrl;
  final String instagramLink;
  final String twitterLink;
  final int followersCount;
  final int followingCount;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.bio = '',
    this.profilePictureUrl = '',
    this.instagramLink = '',
    this.twitterLink = '',
    this.followersCount = 0,
    this.followingCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'bio': bio,
      'profilePictureUrl': profilePictureUrl,
      'instagramLink': instagramLink,
      'twitterLink': twitterLink,
      'followersCount': followersCount,
      'followingCount': followingCount,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Enthusiast',
      bio: json['bio'] ?? '',
      profilePictureUrl: json['profilePictureUrl'] ?? '',
      instagramLink: json['instagramLink'] ?? '',
      twitterLink: json['twitterLink'] ?? '',
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? bio,
    String? profilePictureUrl,
    String? instagramLink,
    String? twitterLink,
    int? followersCount,
    int? followingCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      instagramLink: instagramLink ?? this.instagramLink,
      twitterLink: twitterLink ?? this.twitterLink,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}
