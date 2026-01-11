class User {
  final String id;
  final String username;
  final String email;
  final String avatar;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.avatar,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? 'Utilisateur',
      email: json['email']?.toString() ?? '',
      avatar: json['avatar']?.toString() ??
          'https://api.dicebear.com/7.x/avataaars/svg?seed=${json['username']?.toString() ?? 'default'}',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar': avatar,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
