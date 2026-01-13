import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  
  String _category = "Main Course"; // Mặc định
  bool _isSpicy = false;
  bool _isVeg = false;
  bool _isLoading = false;

  void _submit() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập tên và giá!")));
      return;
    }

    setState(() => _isLoading = true);

    final success = await ApiService.addMenuItem({
      "name": _nameController.text,
      "description": _descController.text,
      "price": double.tryParse(_priceController.text) ?? 0,
      "category": _category,
      "image_url": _imageController.text,
      "is_spicy": _isSpicy,
      "is_vegetarian": _isVeg,
      "preparation_time": 15,
      "is_available": true
    });

    setState(() => _isLoading = false);

    // --- SỬA LỖI: Async Gap ---
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thêm món thành công!")));
      Navigator.pop(context, true); // Trả về true để reload list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi khi thêm món!"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thêm Món Mới"), backgroundColor: Colors.red[800], foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Tên món ăn", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: "Mô tả", border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Giá tiền (VNĐ)", border: OutlineInputBorder(), suffixText: "đ"),
            ),
            const SizedBox(height: 10),
            
            // --- DROPDOWN ---
            DropdownButtonFormField<String>(
              initialValue: _category, // Dùng value để sync với biến _category
              decoration: const InputDecoration(labelText: "Danh mục", border: OutlineInputBorder()),
              items: ["Appetizer", "Main Course", "Dessert", "Beverage", "Soup"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            
            const SizedBox(height: 10),
            TextField(
              controller: _imageController,
              decoration: const InputDecoration(labelText: "Link ảnh (URL)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.link)),
            ),
            const SizedBox(height: 10),
            
            // --- SWITCHES ---
            SwitchListTile(
              title: const Text("Món Cay? 🌶️"),
              value: _isSpicy,
              onChanged: (v) => setState(() => _isSpicy = v),
            ),
            SwitchListTile(
              title: const Text("Món Chay? 🌿"),
              value: _isVeg,
              onChanged: (v) => setState(() => _isVeg = v),
            ),
            
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text("LƯU MÓN ĂN", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}