import 'package:mongo_dart/mongo_dart.dart';
import 'models/user.dart';

class MongoDatabase {
  static late Db _db;
  static late DbCollection _collection;

  /// Kết nối MongoDB
  static Future<void> connect() async {
    try {
      _db = await Db.create("mongodb://10.0.2.2:27017/user_crud");
      await _db.open();
      _collection = _db.collection("User");
      print("✅ Connected to MongoDB");
    } catch (e) {
      print("❌ Error connecting to MongoDB: $e");
    }
  }
    /// Đăng ký người dùng mới
  static Future<String> registerUser(User user) async {
    try {
      final existing = await _collection.findOne({'email': user.email});
      if (existing != null) {
        return "⚠️ Email already exists!";
      }
      await _collection.insertOne(user.toMap());
      return "✅ Registered successfully!";
    } catch (e) {
      return "❌ Error: $e";
    }
  }

  /// Đăng nhập
  static Future<User?> loginUser(String email, String password) async {
    try {
      final user = await _collection.findOne({
        'email': email,
        'password': password,
      });
      if (user != null) {
        return User.fromMap(user);
      }
      return null;
    } catch (e) {
      print("❌ Login error: $e");
      return null;
    }
  }


  /// Thêm user mới
  static Future<void> insert(User user) async {
    try {
      await _collection.insertOne(user.toMap());
      print("✅ User inserted successfully!");
    } catch (e) {
      print("❌ Error inserting user: $e");
    }
  }

  /// Lấy toàn bộ user
  static Future<List<Map<String, dynamic>>> getDocuments() async {
    try {
      final users = await _collection.find().toList();
      return users;
    } catch (e) {
      print("❌ Error fetching users: $e");
      return [];
    }
  }

  /// Tìm user theo _id
  static Future<Map<String, dynamic>> currentUser(dynamic id) async {
    try {
      final objectId = id is ObjectId ? id : ObjectId.parse(id.toString());
      final user = await _collection.findOne(where.id(objectId));
      return user ?? {};
    } catch (e) {
      print("❌ Error finding user: $e");
      return {};
    }
  }

  /// 🧩 Cập nhật user theo _id
  static Future<bool> update(dynamic id, User user) async {
    try {
      final objectId = id is ObjectId ? id : ObjectId.parse(id.toString());

      final result = await _collection.updateOne(
        where.id(objectId),
        modify
            .set('username', user.username)
            .set('email', user.email)
            .set('password', user.password)
            .set('image', user.image),
      );

      if (result.isSuccess) {
        print("✅ User updated successfully");
        return true;
      } else {
        print("⚠️ Update failed: ${result.writeError?.errmsg}");
        return false;
      }
    } catch (e) {
      print("❌ Error updating user: $e");
      return false;
    }
  }

  /// Xóa user theo _id
  static Future<bool> deleteUser(dynamic id) async {
    try {
      final objectId = id is ObjectId ? id : ObjectId.parse(id.toString());
      final result = await _collection.deleteOne(where.id(objectId));

      if (result.isSuccess) {
        print("✅ User deleted successfully");
        return true;
      } else {
        print("⚠️ Delete failed: ${result.writeError?.errmsg}");
        return false;
      }
    } catch (e) {
      print("❌ Error deleting user: $e");
      return false;
    }
  }

  /// Đóng kết nối
  static Future<void> close() async {
    await _db.close();
    print("🔒 MongoDB connection closed");
  }
}
