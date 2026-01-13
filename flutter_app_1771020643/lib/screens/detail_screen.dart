import 'package:flutter/material.dart';
// Sửa tên package theo đúng dự án của bạn
import 'package:flutter_app_1771020643/models/menu_item.dart';

class DetailScreen extends StatelessWidget {
  final MenuItem item;

  const DetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // Xử lý giá trị an toàn ngay đầu hàm build
    final String displayName = item.name ?? "Món chưa có tên";
    final String displayCategory = item.category ?? "Khác";
    final String displayDesc = item.description ?? "Chưa có mô tả chi tiết cho món ăn này.";
    final String displayImage = item.imageUrl ?? "";

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: Colors.orange,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(displayName, 
                  style: const TextStyle(
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                  )),
              background: Hero(
                tag: 'img_${item.id}',
                child: Container(
                  color: Colors.orange[100],
                  child: displayImage.isNotEmpty
                      ? Image.network(
                          displayImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                                child: Icon(Icons.broken_image, size: 60, color: Colors.white));
                          },
                        )
                      : const Icon(Icons.fastfood, size: 100, color: Colors.orange),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30), 
                    topRight: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(displayCategory.toUpperCase()),
                        backgroundColor: Colors.orange[50],
                        labelStyle: TextStyle(color: Colors.orange[800], fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${item.price.toStringAsFixed(0)} đ",
                        style: const TextStyle(fontSize: 24, color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildInfoChip(Icons.access_time, "${item.preparationTime} phút", Colors.blue),
                      const SizedBox(width: 10),
                      if (item.isSpicy) 
                        _buildInfoChip(Icons.local_fire_department, "Cay", Colors.red),
                      if (item.isVegetarian) 
                        const SizedBox(width: 10),
                      if (item.isVegetarian) 
                         _buildInfoChip(Icons.eco, "Chay", Colors.green),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text("Mô tả", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    displayDesc,
                    style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.white,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text("Đã thêm món vào đơn!"))
               );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[800],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("ĐẶT MÓN", style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}