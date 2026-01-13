import 'package:flutter/material.dart';
import 'package:flutter_app_1771020643/services/api_service.dart';
import 'menu_screen.dart';
import 'register_screen.dart'; // Import file bạn vừa làm

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: "sv1771020643@test.com");
  final _passController = TextEditingController(text: "123456");
  bool _isLoading = false;

  void _handleLogin() async {
    if (_emailController.text.isEmpty || _passController.text.isEmpty) return;

    setState(() => _isLoading = true);
    final result = await ApiService.login(_emailController.text, _passController.text);
    setState(() => _isLoading = false);

    // ... code cũ
    if (result != null && mounted) {
      // Lấy thông tin từ API trả về
      final user = result['user'];
      final role = user['role'] ?? 'customer'; // Lấy quyền (admin/customer)
      final userId = user['id'].toString();    // Lấy ID để xem lịch sử
      final studentId = result['student_id'] ?? 'Unknown';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MenuScreen(
            studentId: studentId,
            userRole: role,   // <--- Truyền Role
            userId: userId,   // <--- Truyền ID
          ),
        ),
      );
    } 
    // ... code cũ
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF512F), Color(0xFFDD2476)], 
            begin: Alignment.topLeft, end: Alignment.bottomRight
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40, backgroundColor: Colors.orange,
                      child: Icon(Icons.restaurant, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text("LOGIN EXAM", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email)),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800], foregroundColor: Colors.white),
                        child: _isLoading ? const CircularProgressIndicator() : const Text("ĐĂNG NHẬP"),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen()));
                      },
                      child: const Text("Chưa có tài khoản? Đăng ký ngay"),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}