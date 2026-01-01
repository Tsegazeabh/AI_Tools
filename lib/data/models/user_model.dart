enum UserRole {
  user,
  admin,
}

class UserModel {
  final int? id;
  final String username;
  final String email;
  final String passwordHash;
  final int createdAt;
  final UserRole role;

  UserModel({
    this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.role = UserRole.user,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password_hash': passwordHash,
      'created_at': createdAt,
      'role': role.name,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      username: map['username'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      createdAt: map['created_at'] as int,
      role: map['role'] != null
          ? UserRole.values.firstWhere(
              (e) => e.name == map['role'],
              orElse: () => UserRole.user,
            )
          : UserRole.user,
    );
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? passwordHash,
    int? createdAt,
    UserRole? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
    );
  }

  bool get isAdmin => role == UserRole.admin;
}

