import 'package:flutter/material.dart';
import 'package:user_crud/database.dart';
import 'package:user_crud/homePage.dart';
import 'package:user_crud/models/user.dart';

class UpdateUser extends StatefulWidget {
  final Map<String, dynamic> user;

  const UpdateUser({Key? key, required this.user}) : super(key: key);

  @override
  State<UpdateUser> createState() => _UpdateUserState();
}

class _UpdateUserState extends State<UpdateUser> {
  late TextEditingController _username;
  late TextEditingController _email;
  late TextEditingController _password;
  late TextEditingController _image;

  double? h, w;

  @override
  void initState() {
    super.initState();
    _username = TextEditingController(text: widget.user["username"] ?? "");
    _email = TextEditingController(text: widget.user["email"] ?? "");
    _password = TextEditingController(text: widget.user["password"] ?? "");
    _image = TextEditingController(text: widget.user["image"] ?? "");
  }

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    h = MediaQuery.of(context).size.height;
    w = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Update User"),
        centerTitle: true,
        backgroundColor: const Color.from(alpha: 1, red: 0, green: 0.588, blue: 0.533),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(w! / 15),
        child: Column(
          children: [
            _buildField("Username", _username, Icons.person),
            const SizedBox(height: 15),
            _buildField("Email", _email, Icons.email,
                type: TextInputType.emailAddress),
            const SizedBox(height: 15),
            _buildField("Password", _password, Icons.lock, obscure: true),
            const SizedBox(height: 15),
            _buildField("Image URL", _image, Icons.image),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _updateUser,
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
              style: ElevatedButton.styleFrom(
                backgroundColor:  const Color.from(alpha: 1, red: 0, green: 0.588, blue: 0.533),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 15),
                textStyle: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon,
      {bool obscure = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _updateUser() async {
    if (_username.text.isEmpty ||
        _email.text.isEmpty ||
        _password.text.isEmpty) {
      _showMessage("Please fill all required fields");
      return;
    }

    final updatedUser = User(
      username: _username.text.trim(),
      email: _email.text.trim(),
      password: _password.text.trim(),
      image: _image.text.trim().isEmpty ? null : _image.text.trim(),
    );

    // 🔹 Lấy _id trực tiếp từ user được truyền vào widget
    final id = widget.user["_id"];
    if (id == null) {
      _showMessage("User ID not found!");
      return;
    }

    // 🔹 Gọi cập nhật trong MongoDatabase
    final result = await MongoDatabase.update(id, updatedUser);

    if (!mounted) return;
    if (result) {
      _showMessage("User updated successfully!", success: true);
    } else {
      _showMessage("Failed to update user!");
    }
  }

  void _showMessage(String msg, {bool success = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: success ? Colors.green[50] : Colors.red[50],
        title: Text(
          msg,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: success ? Colors.green[900] : Colors.red[900],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // đóng dialog
              if (success) {
                // quay lại trang chủ khi cập nhật thành công
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              }
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
