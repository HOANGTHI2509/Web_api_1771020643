import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  
  String _category = "Main Course"; // Mặc định
  bool _isSpicy = false;
  bool _isVegetarian = false;
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      "name": _nameController.text,
      "description": _descController.text,
      "price": double.tryParse(_priceController.text) ?? 0,
      "image_url": _imageController.text,
      "category": _category,
      "is_spicy": _isSpicy,
      "is_vegetarian": _isVegetarian,
      "is_available": true
    };

    final success = await ApiService.addMenuItem(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thêm món thành công!")));
      Navigator.pop(context, true); // Trả về true để màn hình cũ reload
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi khi thêm món!"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thêm Món Mới"), backgroundColor: Colors.red),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Tên món ăn"),
                validator: (v) => v!.isEmpty ? "Cần nhập tên" : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Giá (VNĐ)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Cần nhập giá" : null,
              ),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: "Danh mục"),
                items: ["Appetizer", "Main Course", "Dessert", "Beverage", "Soup"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Mô tả"),
                maxLines: 2,
              ),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: "Link ảnh (URL)"),
              ),
              SwitchListTile(
                title: const Text("Món Cay?"),
                value: _isSpicy,
                onChanged: (v) => setState(() => _isSpicy = v),
              ),
              SwitchListTile(
                title: const Text("Món Chay?"),
                value: _isVegetarian,
                onChanged: (v) => setState(() => _isVegetarian = v),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("LƯU MÓN ĂN"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}