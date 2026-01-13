import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class DetailScreen extends StatelessWidget {
  final MenuItem item;
  final bool isAdmin; //

  const DetailScreen({
    super.key,
    required this.item,
    required this.isAdmin, //
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(item.name ?? "Chi tiết món"),
        backgroundColor: isAdmin
            ? Colors.red
            : Colors.orange, // Đổi màu theo quyền
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh món ăn
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 250,
                  child: item.imageUrl != null
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.fastfood,
                              size: 50,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.orange[100],
                          child: const Icon(
                            Icons.fastfood,
                            size: 80,
                            color: Colors.orange,
                          ),
                        ),
                ),
                // Hiển thị Rating nếu có
                if (item.rating != null)
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.yellow,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${item.rating}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên và Giá
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name ?? "Tên món",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        "${item.price.toStringAsFixed(0)} đ",
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Tags (Cay/Chay/Available)
                  Wrap(
                    spacing: 8,
                    children: [
                      if (item.isSpicy)
                        Chip(
                          label: const Text(
                            "Cay 🌶️",
                            style: TextStyle(color: Colors.red),
                          ),
                          backgroundColor: Colors.red[50],
                        ),
                      if (item.isVegetarian)
                        Chip(
                          label: const Text(
                            "Món Chay 🌿",
                            style: TextStyle(color: Colors.green),
                          ),
                          backgroundColor: Colors.green[50],
                        ),
                      Chip(
                        label: Text(item.isAvailable ? "Còn hàng" : "Hết hàng"),
                        backgroundColor: item.isAvailable
                            ? Colors.blue[50]
                            : Colors.grey[300],
                        labelStyle: TextStyle(
                          color: item.isAvailable ? Colors.blue : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 30),

                  // Mô tả
                  const Text(
                    "Mô tả:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description ??
                        "Chưa có mô tả chi tiết cho món ăn này.",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Thông tin thêm
                  Row(
                    children: [
                      const Icon(Icons.timer, color: Colors.grey, size: 20),
                      const SizedBox(width: 5),
                      Text("Chuẩn bị: ${item.preparationTime} phút"),
                      const SizedBox(width: 20),
                      const Icon(Icons.category, color: Colors.grey, size: 20),
                      const SizedBox(width: 5),
                      Text("Loại: ${item.category ?? 'Món chính'}"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // --- LOGIC QUAN TRỌNG Ở ĐÂY ---
      // Nếu là Admin -> Ẩn nút (null)
      // Nếu là User -> Hiện nút "Đặt món ngay"
      bottomNavigationBar: isAdmin
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  // Vì User đặt bàn qua màn hình Booking/Lịch sử nên ở đây chỉ thông báo
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Vui lòng vào mục 'Đặt Bàn' hoặc 'Lịch Sử' để gọi món này!",
                      ),
                    ),
                  );
                  Navigator.pop(context); // Quay lại menu
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[800],
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                label: const Text(
                  "GỌI MÓN NÀY",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
    );
  }
}
