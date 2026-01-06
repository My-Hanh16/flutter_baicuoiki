import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';
import '../models/product.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ProductController _controller = ProductController();

  // ✅ FIX: GIỮ FUTURE – KHÔNG GỌI API LẠI
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();

    // ✅ API GỌI 1 LẦN DUY NHẤT
    _productsFuture = _controller.getProducts();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thuê áo quần'),
      ),
      body: Column(
        children: [
          _searchBar(),
          _categoryBar(theme),
          Expanded(child: _productList(theme)),
        ],
      ),
    );
  }

  // ================= SEARCH =================
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm áo quần...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ================= CATEGORY =================
  Widget _categoryBar(ThemeData theme) {
    final categories = ['Tất cả', 'Váy', 'Áo', 'Vest', 'Quần'];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) {
          final selected = i == 0;
          return Chip(
            label: Text(categories[i]),
            backgroundColor:
                selected ? theme.colorScheme.primary : Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: categories.length,
      ),
    );
  }

  // ================= PRODUCT LIST (FIXED) =================
  Widget _productList(ThemeData theme) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture, // ✅ dùng lại Future
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const Center(child: Text('Không có sản phẩm'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (_, index) {
            return _productCard(products[index], theme);
          },
        );
      },
    );
  }

  // ================= PRODUCT CARD =================
  Widget _productCard(Product p, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p.image,
                width: 80,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 80),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(p.category),
                  const SizedBox(height: 6),
                  Text(
                    '${p.price} đ / ngày',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: p.sizes.map((s) => Chip(label: Text(s))).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
