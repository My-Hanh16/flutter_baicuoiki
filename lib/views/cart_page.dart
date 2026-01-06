import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/cart_service.dart';
import '../pages/order_info_cart_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartService cartService = CartService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: cartService.getCartItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Giỏ hàng trống'));
          }

          final docs = snapshot.data!.docs;

          /// ================= TẠM TÍNH =================
          int total = 0;
          for (final doc in docs) {
            final data = doc.data();
            final int price = (data['price'] as num?)?.toInt() ?? 0;
            final int quantity = (data['quantity'] as num?)?.toInt() ?? 1;
            total += price * quantity;
          }

          return Column(
            children: [
              /// ================= DANH SÁCH =================
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, i) {
                    final doc = docs[i];
                    final item = doc.data();

                    final int quantity =
                        (item['quantity'] as num?)?.toInt() ?? 1;

                    return ListTile(
                      key: ValueKey(doc.id),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          item['image'] ?? '',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image, size: 40),
                        ),
                      ),
                      title: Text(
                        item['name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Row(
                        children: [
                          Text('Size: ${item['size'] ?? '-'}'),
                          const SizedBox(width: 12),

                          /// ➖
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: quantity > 1
                                ? () {
                                    cartService.updateQuantity(
                                      doc.id,
                                      quantity - 1,
                                    );
                                  }
                                : null,
                          ),

                          Text(
                            '$quantity',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),

                          /// ➕
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              cartService.updateQuantity(
                                doc.id,
                                quantity + 1,
                              );
                            },
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          cartService.removeItem(doc.id);
                        },
                      ),
                    );
                  },
                ),
              ),

              /// ================= FOOTER =================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 6),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tạm tính:'),
                        Text(
                          '$total đ',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    /// ================= THUÊ NGAY =================
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          /// 🔥 SNAPSHOT MỚI NHẤT
                          final snapshot =
                              await cartService.getCartItems().first;

                          /// 🔥 BUILD ITEMS CHUẨN
                          final items = snapshot.docs.map((doc) {
                            final data = doc.data();

                            return {
                              /// ⚠️ BẮT BUỘC: id để trả đồ
                              'id': data['productId'] ?? doc.id,

                              'name': data['name'] ?? '',
                              'price': (data['price'] as num?)?.toInt() ?? 0,
                              'quantity':
                                  (data['quantity'] as num?)?.toInt() ?? 1,
                              'size': data['size'] ?? '',
                              'image': data['image'] ?? '',
                            };
                          }).toList();

                          if (!context.mounted) return;

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderInfoCartPage(
                                items: items,
                                customerName: '',
                                customerPhone: '',
                                customerAddress: '',
                              ),
                            ),
                          );
                        },
                        child: const Text('THUÊ NGAY'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
