import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Tắt chữ debug góc phải
      title: 'Restaurant 1771020643',
      theme: ThemeData(
        primarySwatch: Colors.orange, // Màu chủ đạo
        useMaterial3: true,
      ),
      home: const LoginScreen(), // Màn hình đầu tiên là Login
    );
  }
}