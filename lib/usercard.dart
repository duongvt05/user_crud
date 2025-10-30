import 'package:flutter/material.dart';
import 'package:user_crud/updateUser.dart';
import 'database.dart';
import 'homePage.dart';
import 'models/user.dart';
import 'package:user_crud/updateUser.dart';


class UserCard extends StatefulWidget {
  final Map<String, dynamic> user;
  const UserCard({Key? key, required this.user}) : super(key: key);

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard> {
  late User u;
  var h, w;

  @override
  Widget build(BuildContext context) {
    h = MediaQuery.of(context).size.height;
    w = MediaQuery.of(context).size.width;

    final String username = widget.user["username"] ?? "";
    final String email = widget.user["email"] ?? "";
    final String password = widget.user["password"] ?? "";
    final String image = widget.user["image"] ?? "";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.01),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 3,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            // Ảnh đại diện
            CircleAvatar(
              radius: h * 0.045,
              backgroundColor: Colors.blueAccent.withOpacity(0.2),
              backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
              child: image.isEmpty
                  ? const Icon(Icons.person, color: Colors.blueAccent, size: 35)
                  : null,
            ),
            SizedBox(width: w * 0.05),

            // Thông tin người dùng
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Password: $password",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            // Nút chức năng
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                  tooltip: "Edit User",
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateUser(
                          user: widget.user,
                        ),
                      ),
                    ).then((value) => setState(() {}));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  tooltip: "Delete User",
                  onPressed: () async {
                    await MongoDatabase.deleteUser(widget.user["_id"]);
                    await showDialog(
                      context: context,
                      builder: (BuildContext context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        title: const Text(
                          'User Deleted Successfully!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black87),
                        ),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.blueAccent,
                            ),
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void getUser() async {
    final data = await MongoDatabase.currentUser(widget.user["_id"]);
    if (data.isNotEmpty) {
      setState(() {
        u = User.fromMap(data);
      });
    }
  }
}
