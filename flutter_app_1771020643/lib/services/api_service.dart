import 'dart:convert';
import 'package:http/http.dart' as http;
// Đảm bảo import đúng model của bạn
import '../models/menu_item.dart';

class ApiService {
  // =======================================================================
  // CẤU HÌNH ĐƯỜNG DẪN SERVER (BASE URL)
  // =======================================================================
  
  // 1. Nếu chạy trên Web (Edge/Chrome) hoặc iOS Simulator:
  static const String baseUrl = "http://localhost:3000"; 

  // 2. Nếu chạy trên Android Emulator (Máy ảo Android):
  // static const String baseUrl = "http://10.0.2.2:3000"; 

  // =======================================================================
  // BIẾN TOÀN CỤC
  // =======================================================================
  
  // Lưu Token sau khi đăng nhập để dùng cho các request cần quyền (Admin/User)
  static String? authToken; 

  // =======================================================================
  // 1. AUTHENTICATION (Đăng ký / Đăng nhập)
  // =======================================================================

  // Đăng ký tài khoản
  static Future<bool> register(String email, String password, String name, String phone, String address) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "email": email,
          "password": password,
          "full_name": name,
          "phone_number": phone,
          "address": address
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  // Đăng nhập (Lưu Token)
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // QUAN TRỌNG: Lưu token lại để dùng sau này
        authToken = data['token']; 
        return data;
      }
      return null;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  // =======================================================================
  // 2. MENU MANAGEMENT (Menu, Thêm, Xóa)
  // =======================================================================

  // Lấy danh sách món ăn (Public - Không cần Token)
  static Future<List<MenuItem>> fetchMenu() async {
    try {
      // Lấy limit=100 để hiển thị hết danh sách
      final response = await http.get(Uri.parse('$baseUrl/api/menu-items?limit=100'));
      
      if (response.statusCode == 200) {
        final dynamic jsonResponse = jsonDecode(response.body);
        List<dynamic> listData = [];

        // Xử lý logic phân trang: Backend trả về { data: [...] } hoặc [...]
        if (jsonResponse is List) {
          listData = jsonResponse;
        } else if (jsonResponse is Map<String, dynamic> && jsonResponse.containsKey('data')) {
          listData = jsonResponse['data'];
        }
        
        return listData.map((json) => MenuItem.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Menu Error: $e");
      return [];
    }
  }

  // [ADMIN] Thêm món mới (Cần Token)
  static Future<bool> addMenuItem(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/menu-items'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken', // Gửi Token Admin
        },
        body: jsonEncode(data),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Add Item Error: $e");
      return false;
    }
  }

  // [ADMIN] Xóa món ăn (Cần Token)
  static Future<bool> deleteItem(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/menu-items/$id'),
        headers: {
          'Authorization': 'Bearer $authToken', // Gửi Token Admin
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Delete Item Error: $e");
      return false;
    }
  }

  // =======================================================================
  // 3. BOOKING & HISTORY (Đặt bàn, Gọi món, Lịch sử)
  // =======================================================================

  // [USER] Tạo đơn đặt bàn mới
  static Future<bool> createReservation(String date, int guests, String request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reservations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken' // Cần Token User
        },
        body: jsonEncode({
          "reservation_date": date,
          "number_of_guests": guests,
          "special_requests": request
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Create Reservation Error: $e");
      return false;
    }
  }

  // [USER] Xem lịch sử đặt bàn
  static Future<List<dynamic>> fetchHistory(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/customers/$userId/reservations'),
        headers: {'Authorization': 'Bearer $authToken'},
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['data'] ?? [];
      }
      return [];
    } catch (e) {
      print("History Error: $e");
      return [];
    }
  }

  // [USER] Gọi món (Thêm món vào đơn hàng)
  static Future<bool> addReservationItem(int reservationId, int menuItemId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reservations/$reservationId/items'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken'
        },
        body: jsonEncode({
          "menu_item_id": menuItemId,
          "quantity": quantity
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Order Food Error: $e");
      return false;
    }
  }

  // [USER] Hủy đơn đặt bàn
  static Future<bool> cancelReservation(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/reservations/$id'),
        headers: {'Authorization': 'Bearer $authToken'},
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Cancel Error: $e");
      return false;
    }
  }
}