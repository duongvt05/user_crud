import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'database.dart';
import 'login_page.dart'; // ⚠️ Thay vì import 'home.dart'

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MongoDatabase.connect(); // Kết nối MongoDB
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MongoDB Login Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LoginPage(), // ⚠️ Đặt LoginPage làm trang đầu tiên
    );
  }
}
