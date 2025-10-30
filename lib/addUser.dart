import 'package:flutter/material.dart';
import 'package:user_crud/database.dart';
import 'package:user_crud/models/user.dart';

import 'package:mongo_dart/mongo_dart.dart' as M;

import 'homePage.dart';

class AddUser extends StatefulWidget {
  const AddUser({Key? key}) : super(key: key);

  @override
  State<AddUser> createState() => _AddUserState();
}

class _AddUserState extends State<AddUser> {
  late TextEditingController _username;
  late TextEditingController _email;
  late TextEditingController _password;
  late TextEditingController _image;

  var h, w;

  @override
  void initState() {
    super.initState();
    _username = TextEditingController(text: "");
    _email = TextEditingController(text: "");
    _password = TextEditingController(text: "");
    _image = TextEditingController(text: "");
  }

  @override
  Widget build(BuildContext context) {
    h = MediaQuery.of(context).size.height;
    w = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add User"),
        backgroundColor:  const Color.from(alpha: 1, red: 0, green: 0.588, blue: 0.533),
      ),
      body: ListView(
        padding: EdgeInsets.all(w / 20),
        children: [
          _buildTextField(_username, "Username"),
          SizedBox(height: h / 50),
          _buildTextField(_email, "Email", type: TextInputType.emailAddress),
          SizedBox(height: h / 50),
          _buildTextField(_password, "Password", obscure: true),
          SizedBox(height: h / 50),
          _buildTextField(_image, "Image (URL)"),
          SizedBox(height: h / 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.from(alpha: 1, red: 0, green: 0.588, blue: 0.533),
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await createUser();
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text(
                    'User added successfully!',
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                      ),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            },
            child: const Text(
              "Add User",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType type = TextInputType.text, bool obscure = false}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: EdgeInsets.all(12),
      ),
    );
  }

  Future<void> createUser() async {
    final user = User(
    
      username: _username.text.trim(),
      email: _email.text.trim(),
      password: _password.text.trim(),
      image: _image.text.trim().isEmpty ? null : _image.text.trim(),
    );
    await MongoDatabase.insert(user);
  }
}
