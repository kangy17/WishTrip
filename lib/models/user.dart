class User {
final String? id;
  final String username;
  final String displayName;
  final String passwordHash;
  final String salt;
  final String? avatarPath;

  User({
    this.id,
    required this.username,
    required this.displayName,
    required this.passwordHash,
    required this.salt,
    this.avatarPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'displayName': displayName,
      'passwordHash': passwordHash,
      'salt': salt,
      'avatarPath': avatarPath,
    };
  }

  factory User.fromMap(Map<String, dynamic> m) {
    return User(
      id: m['id'] as String?,
      username: m['username'] as String,
      displayName: m['displayName'] as String,
      passwordHash: m['passwordHash'] as String,
      salt: m['salt'] as String,
      avatarPath: m['avatarPath'] as String?,
    );
  }
}
