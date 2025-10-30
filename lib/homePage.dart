import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import 'database.dart';
import 'models/user.dart';
import 'addUser.dart';
import 'updateUser.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> _userList;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    setState(() {
      _userList = MongoDatabase.getDocuments();
    });
  }

  Future<void> _deleteUser(ObjectId id) async {
    bool success = await MongoDatabase.deleteUser(id);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🗑 User deleted successfully")),
      );
      _loadUsers();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to delete user")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(" Users"),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _userList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No users found"));
          }

          final users = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              _loadUsers();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final id = user['_id'] as ObjectId;
                final username = user['username'] ?? 'Unknown';
                final email = user['email'] ?? 'No email';
                final image = user['image'] ?? '';

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: image.isNotEmpty
                        ? CircleAvatar(backgroundImage: NetworkImage(image))
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(username,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Text(email),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () async {
                        await _deleteUser(id);
                      },
                    ),
                    onTap: () async {
                      // 👉 Khi bấm vào user sẽ chuyển sang trang sửa
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UpdateUser(user: user),
                        ),
                      );
                      _loadUsers(); // Cập nhật lại danh sách sau khi sửa
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color.from(alpha: 1, red: 0, green: 0.588, blue: 0.533),
        icon: const Icon(Icons.add),
        label: const Text("Add User"),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddUser()),
          );
          _loadUsers(); // Cập nhật lại danh sách sau khi thêm
        },
      ),
    );
  }
}
