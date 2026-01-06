class Product {
  final String id;
  final String name;
  final int price;
  final String category;
  final List<String> sizes;
  final String image; // ảnh chính
  final List<String> images; // ảnh phụ
  final String description;
  final bool available;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.sizes,
    required this.image,
    required this.images,
    required this.description,
    this.available = true,
  });

  /// 🔥 QUAN TRỌNG: GỘP ẢNH (AN TOÀN)
  List<String> get displayImages {
    final list = <String>[];

    if (image.trim().isNotEmpty) {
      list.add(image.trim());
    }

    for (final img in images) {
      if (img.trim().isNotEmpty && !list.contains(img.trim())) {
        list.add(img.trim());
      }
    }

    return list;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    // ===== PRICE SAFE PARSE =====
    int parsePrice(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    // ===== STRING LIST SAFE =====
    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value.where((e) => e != null).map((e) => e.toString()).toList();
      }
      return [];
    }

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: parsePrice(json['price']),
      category: json['category']?.toString() ?? '',
      sizes: parseStringList(json['sizes']),
      image: json['image']?.toString() ?? '',
      images: parseStringList(json['images']),
      description: json['description']?.toString() ?? '',
      available: json['available'] is bool ? json['available'] : true,
    );
  }

  /// ✅ TIỆN ÍCH DÙNG SAU (KHÔNG ẢNH HƯỞNG CODE CŨ)
  bool get isAvailable => available;
}
