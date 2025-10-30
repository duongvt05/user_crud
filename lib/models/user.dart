import 'package:mongo_dart/mongo_dart.dart';

class User {
  String username;
  String email;
  String password;
  String? image;

  User({
    required this.username,
    required this.email,
    required this.password,
    this.image,
  });

  /// Chuyển đối tượng User sang Map để lưu vào MongoDB
  Map<String, dynamic> toMap() {
    return {
      "username": username,
      "email": email,
      "password": password,
      "image": image,
    };
  }

  /// Lấy dữ liệu từ Map (MongoDB document) để tạo đối tượng User
  User.fromMap(Map<String, dynamic> map)
      : username = map['username'] ?? '',
        email = map['email'] ?? '',
        password = map['password'] ?? '',
        image = map['image'];
}
