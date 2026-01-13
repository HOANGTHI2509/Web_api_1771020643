import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/menu_item.dart';

class HistoryScreen extends StatefulWidget {
  final String userId;
  const HistoryScreen({super.key, required this.userId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<dynamic>> _historyFuture;
  List<MenuItem> _menuList = []; // Danh sách món ăn từ Server

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _loadMenuForSelection();
  }

  void _loadHistory() {
    setState(() {
      _historyFuture = ApiService.fetchHistory(widget.userId);
    });
  }

  // Tải danh sách món ăn sẵn
  void _loadMenuForSelection() async {
    _menuList = await ApiService.fetchMenu();
  }

  // Hàm Hủy đơn
  void _cancelOrder(int id) async {
    final confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Hủy đơn?"),
        content: const Text("Bạn chắc chắn muốn hủy đơn đặt bàn này?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Không")),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Hủy Đơn", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ApiService.cancelReservation(id);
      if (success) {
        _loadHistory();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã hủy đơn thành công")));
      }
    }
  }

  // --- HÀM GỌI MÓN (ĐÃ NÂNG CẤP: CHỌN NHIỀU MÓN) ---
  void _orderFood(int reservationId) {
    // Map lưu trữ số lượng: Key = ID món, Value = Số lượng
    Map<int, int> selectedItems = {}; 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Để popup full chiều cao nếu cần
      builder: (context) {
        // Dùng StatefulBuilder để cập nhật giao diện bên trong BottomSheet
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            
            // Tính tổng món đã chọn
            int totalCount = 0;
            selectedItems.forEach((key, value) => totalCount += value);

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.7, // Chiếm 70% màn hình
              child: Column(
                children: [
                  const Text("Chọn món ăn", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  
                  // Danh sách món ăn
                  Expanded(
                    child: ListView.builder(
                      itemCount: _menuList.length,
                      itemBuilder: (context, index) {
                        final item = _menuList[index];
                        final qty = selectedItems[item.id] ?? 0;

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? Image.network(item.imageUrl!, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s)=>const Icon(Icons.fastfood, color: Colors.orange))
                                  : const Icon(Icons.fastfood, color: Colors.orange, size: 40),
                            ),
                            title: Text(item.name ?? "Món", style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("${item.price.toStringAsFixed(0)} đ"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Nút Trừ
                                if (qty > 0)
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                                    onPressed: () {
                                      setSheetState(() {
                                        if (qty > 0) selectedItems[item.id] = qty - 1;
                                        if (selectedItems[item.id] == 0) selectedItems.remove(item.id);
                                      });
                                    },
                                  ),
                                
                                // Số lượng
                                if (qty > 0)
                                  Text("$qty", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                                // Nút Cộng
                                IconButton(
                                  icon: const Icon(Icons.add_circle, color: Colors.green),
                                  onPressed: () {
                                    setSheetState(() {
                                      selectedItems[item.id] = qty + 1;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),
                  
                  // Nút Xác nhận gửi đơn
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: totalCount > 0 ? Colors.green : Colors.grey),
                      onPressed: totalCount == 0 ? null : () async {
                        Navigator.pop(context); // Đóng popup
                        
                        // Hiển thị loading
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đang gửi yêu cầu...")));

                        // Gửi từng món lên Server (Chạy song song)
                        List<Future> requests = [];
                        selectedItems.forEach((menuId, quantity) {
                          if (quantity > 0) {
                            requests.add(ApiService.addReservationItem(reservationId, menuId, quantity));
                          }
                        });

                        // Đợi tất cả request xong
                        await Future.wait(requests);

                        // Reload lại lịch sử
                        _loadHistory();
                        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã thêm các món vào đơn!")));
                      },
                      child: Text("XÁC NHẬN GỌI ($totalCount MÓN)", style: const TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.grey;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lịch sử & Gọi món"), backgroundColor: Colors.orange),
      body: FutureBuilder<List<dynamic>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Bạn chưa có đơn đặt bàn nào"));

          final list = snapshot.data!;
          return ListView.builder(
            itemCount: list.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final order = list[index];
              final status = order['status'];
              final isCancelled = status == 'cancelled';
              final items = order['ReservationItems'] as List<dynamic>? ?? [];

              return Opacity(
                opacity: isCancelled ? 0.6 : 1.0,
                child: Card(
                  elevation: isCancelled ? 0 : 3,
                  color: isCancelled ? Colors.grey[200] : Colors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: _getStatusColor(status).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                      child: Icon(isCancelled ? Icons.cancel : Icons.restaurant, color: _getStatusColor(status)),
                    ),
                    title: Text(
                      "Đơn ${order['reservation_number']} ${isCancelled ? '(ĐÃ HỦY)' : ''}", 
                      style: TextStyle(fontWeight: FontWeight.bold, decoration: isCancelled ? TextDecoration.lineThrough : null)
                    ),
                    subtitle: Text(
                      "Ngày: ${order['reservation_date'].toString().substring(0, 10)} | Bàn: ${order['table_number'] ?? '...'}",
                      style: const TextStyle(fontSize: 12),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(),
                            const Text("Chi tiết món ăn:", style: TextStyle(fontWeight: FontWeight.bold)),
                            if (items.isEmpty) 
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text("⚠️ Chưa gọi món nào. Hãy bấm 'Gọi Món' bên dưới.", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.orange)),
                              ),
                            
                            ...items.map((item) {
                              final menuItem = item['MenuItem'];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text("• ${menuItem != null ? menuItem['name'] : 'Món ???'} (x${item['quantity']})")),
                                    Text("${item['price']} đ"),
                                  ],
                                ),
                              );
                            }),
                            
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Tổng tiền tạm tính:", style: TextStyle(fontWeight: FontWeight.bold)),
                                Text("${order['total']} đ", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                            const SizedBox(height: 15),
                            
                            // NÚT THAO TÁC
                            if (!isCancelled && status != 'completed')
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _orderFood(order['id']),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                      icon: const Icon(Icons.add_shopping_cart),
                                      label: const Text("GỌI MÓN (Chọn nhiều)"),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _cancelOrder(order['id']),
                                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                                      icon: const Icon(Icons.cancel),
                                      label: const Text("HỦY ĐƠN"),
                                    ),
                                  ),
                                ],
                              )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}