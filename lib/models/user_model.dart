class UserModel {
  final String id;
  final String username;
  final String password;
  final bool isSeller;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    this.isSeller = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'isSeller': isSeller,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      isSeller: map['isSeller'] ?? false,
    );
  }
}