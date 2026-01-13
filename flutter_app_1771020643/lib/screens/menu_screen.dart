import 'package:flutter/material.dart';
// Đảm bảo import đúng đường dẫn các file trong project của bạn
import 'package:flutter_app_1771020643/models/menu_item.dart';
import 'package:flutter_app_1771020643/services/api_service.dart';
import 'detail_screen.dart';
import 'login_screen.dart';
import 'history_screen.dart';   // Màn hình lịch sử (User)
import 'add_item_screen.dart';  // Màn hình thêm món (Admin)
import 'booking_screen.dart';   // Màn hình đặt bàn (User)

class MenuScreen extends StatefulWidget {
  final String studentId;
  final String userRole; // Nhận Role (admin/customer)
  final String userId;   // Nhận ID user (để xem lịch sử)

  const MenuScreen({
    super.key,
    required this.studentId,
    required this.userRole,
    required this.userId,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late Future<List<MenuItem>> _menuFuture;
  final TextEditingController _searchController = TextEditingController(); // Controller cho ô tìm kiếm

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // Hàm tải dữ liệu (Có hỗ trợ tìm kiếm)
  void _loadMenu([String? query]) {
    setState(() {
      _menuFuture = ApiService.fetchMenu(query: query);
    });
  }

  // Hàm đăng xuất
  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  // [ADMIN] Hàm xóa món ăn
  void _deleteItem(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc muốn xóa món này không?\nHành động này không thể hoàn tác."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Gọi API xóa
      final success = await ApiService.deleteItem(id);
      
      if (success) {
        _loadMenu(); // Load lại danh sách sau khi xóa
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Đã xóa món ăn thành công!")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Không thể xóa! Có thể món đang nằm trong đơn hàng."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kiểm tra quyền Admin
    bool isAdmin = widget.userRole == 'admin';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      
      // --- APP BAR ---
      appBar: AppBar(
        // Admin màu đỏ, User màu cam
        backgroundColor: isAdmin ? Colors.red[800] : Colors.orange[800],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAdmin ? "QUẢN TRỊ VIÊN" : "THỰC ĐƠN",
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            Text(
              "SV: ${widget.studentId}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Nút Lịch sử (Chỉ hiện cho User)
          if (!isAdmin)
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => HistoryScreen(userId: widget.userId)),
                );
              },
              icon: const Icon(Icons.history, color: Colors.white),
              tooltip: "Lịch sử đặt bàn",
            ),

          // Nút Refresh (Xóa tìm kiếm và load lại)
          IconButton(
            onPressed: () {
              _searchController.clear();
              _loadMenu();
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Tải lại",
          ),

          // Nút Logout
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: "Đăng xuất",
          ),
        ],
      ),

      // --- BODY ---
      body: Column(
        children: [
          // 1. THANH TÌM KIẾM
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Tìm kiếm món ăn...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadMenu(); // Load lại toàn bộ khi xóa
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              ),
              onSubmitted: (value) => _loadMenu(value), // Tìm khi ấn Enter
              textInputAction: TextInputAction.search,
            ),
          ),

          // 2. DANH SÁCH MÓN ĂN
          Expanded(
            child: FutureBuilder<List<MenuItem>>(
              future: _menuFuture,
              builder: (context, snapshot) {
                // Đang tải
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Có lỗi
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 10),
                        Text("Lỗi: ${snapshot.error}", textAlign: TextAlign.center),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () => _loadMenu(),
                          child: const Text("Thử lại"),
                        )
                      ],
                    ),
                  );
                }

                // Danh sách trống
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("Không tìm thấy món nào", style: TextStyle(fontSize: 18, color: Colors.grey)),
                  );
                }

                // Hiển thị danh sách
                final items = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    // Xử lý null safety
                    final String displayName = item.name ?? "Món chưa đặt tên";
                    final String displayImage = item.imageUrl ?? "";
                    final String displayDesc = item.description ?? "Chưa có mô tả";

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 4,
                      child: InkWell(
                        onTap: () {
                          // Chuyển sang màn hình chi tiết, TRUYỀN isAdmin
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (c) => DetailScreen(
                                item: item, 
                                isAdmin: isAdmin // <--- Truyền quyền vào để ẩn/hiện nút đặt
                              )
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(15),
                        child: Row(
                          children: [
                            // --- ẢNH MÓN ---
                            Hero(
                              tag: 'img_${item.id}',
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.orange[100],
                                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(15)),
                                ),
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(15)),
                                  child: displayImage.isNotEmpty
                                      ? Image.network(
                                          displayImage,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) => const Center(
                                            child: Icon(Icons.broken_image, color: Colors.orange),
                                          ),
                                        )
                                      : const Icon(Icons.fastfood, size: 40, color: Colors.orange),
                                ),
                              ),
                            ),

                            // --- THÔNG TIN CHI TIẾT ---
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Tên món
                                    Text(
                                      displayName,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),

                                    // Mô tả ngắn
                                    Text(
                                      displayDesc,
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),

                                    // Giá tiền & Icons
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${item.price.toStringAsFixed(0)} đ",
                                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                        ),
                                        
                                        // Icon Cay/Chay
                                        Row(
                                          children: [
                                            if (item.isSpicy)
                                              const Padding(
                                                padding: EdgeInsets.only(left: 4),
                                                child: Icon(Icons.local_fire_department, size: 20, color: Colors.red),
                                              ),
                                            if (item.isVegetarian)
                                              const Padding(
                                                padding: EdgeInsets.only(left: 4),
                                                child: Icon(Icons.eco, size: 20, color: Colors.green),
                                              ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // --- NÚT HÀNH ĐỘNG ---
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: isAdmin
                                  ? IconButton(
                                      // Admin: Nút Xóa
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteItem(item.id),
                                    )
                                  : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // --- FLOATING ACTION BUTTON (Nút Nổi) ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (isAdmin) {
            // [ADMIN] Mở màn hình Thêm Món
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const AddItemScreen()),
            );
            // Nếu thêm thành công -> Reload menu
            if (result == true) {
              _loadMenu();
            }
          } else {
            // [USER] Mở màn hình Đặt Bàn
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const BookingScreen()),
            );
            // Nếu đặt thành công -> Chuyển sang xem lịch sử
            if (result == true) {
              Navigator.push(
                // ignore: use_build_context_synchronously
                context,
                MaterialPageRoute(builder: (c) => HistoryScreen(userId: widget.userId)),
              );
            }
          }
        },
        // Màu nút: Admin đỏ, User cam
        backgroundColor: isAdmin ? Colors.red[800] : Colors.orange[800],
        foregroundColor: Colors.white,
        // Icon: Admin dấu +, User lịch
        icon: Icon(isAdmin ? Icons.add : Icons.calendar_month),
        // Chữ: Admin "Thêm Món", User "Đặt Bàn"
        label: Text(isAdmin ? "Thêm Món" : "Đặt Bàn"),
      ),
    );
  }
}