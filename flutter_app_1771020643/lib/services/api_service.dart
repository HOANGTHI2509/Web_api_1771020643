import 'dart:convert';
import 'package:flutter/foundation.dart'; // Import để dùng debugPrint
import 'package:http/http.dart' as http;
import '../models/menu_item.dart';

class ApiService {
  // 1. Chạy Web / iOS Simulator:
  static const String baseUrl = "http://localhost:3000"; 
  // 2. Chạy Android Emulator:
  // static const String baseUrl = "http://10.0.2.2:3000"; 

  static String? authToken;

  // --- AUTH ---
  static Future<bool> register(String email, String password, String name, String phone, String address) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "email": email, "password": password, "full_name": name, "phone_number": phone, "address": address
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint("Register Error: $e"); // Sửa print -> debugPrint
      return false;
    }
  }

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        authToken = data['token'];
        return data;
      }
      return null;
    } catch (e) {
      debugPrint("Login Error: $e");
      return null;
    }
  }

  // --- MENU ---
  static Future<List<MenuItem>> fetchMenu({String? query}) async {
    try {
      String url = '$baseUrl/api/menu-items?limit=100';
      if (query != null && query.isNotEmpty) {
        url += '&search=$query';
      }

      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final dynamic jsonResponse = jsonDecode(response.body);
        List<dynamic> listData = [];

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
      debugPrint("Menu Error: $e");
      return [];
    }
  }

  static Future<MenuItem?> fetchMenuItemById(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/menu-items/$id'));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = (json is Map && json.containsKey('data')) ? json['data'] : json;
        return MenuItem.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> addMenuItem(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/menu-items'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $authToken'},
        body: jsonEncode(data),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteItem(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/menu-items/$id'),
        headers: {'Authorization': 'Bearer $authToken'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- BOOKING ---
  static Future<bool> createReservation(String date, int guests, String request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reservations'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $authToken'},
        body: jsonEncode({"reservation_date": date, "number_of_guests": guests, "special_requests": request}),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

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
      return [];
    }
  }

  static Future<bool> addReservationItem(int reservationId, int menuItemId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reservations/$reservationId/items'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $authToken'},
        body: jsonEncode({"menu_item_id": menuItemId, "quantity": quantity}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> cancelReservation(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/reservations/$id'),
        headers: {'Authorization': 'Bearer $authToken'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}