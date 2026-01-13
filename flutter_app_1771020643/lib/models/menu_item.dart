class MenuItem {
  final int id;
  final String? name; // Cho phép null
  final String? description;
  final String? category;
  final double price;
  final String? imageUrl;
  final int preparationTime;
  final bool isSpicy;
  final bool isVegetarian;

  MenuItem({
    required this.id,
    this.name,
    this.description,
    this.category,
    required this.price,
    this.imageUrl,
    this.preparationTime = 15,
    this.isSpicy = false,
    this.isVegetarian = false,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? 0,
      name: json['name']?.toString(),
      description: json['description']?.toString(),
      category: json['category']?.toString(),
      // Ép kiểu giá tiền an toàn tuyệt đối
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl: json['image_url']?.toString(),
      preparationTime: int.tryParse(json['preparation_time'].toString()) ?? 15,
      // Ép kiểu boolean an toàn (chấp nhận cả 1/0 và true/false)
      isSpicy: json['is_spicy'] == 1 || json['is_spicy'] == true,
      isVegetarian: json['is_vegetarian'] == 1 || json['is_vegetarian'] == true,
    );
  }
}