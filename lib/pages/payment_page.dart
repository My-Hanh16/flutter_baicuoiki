import 'package:flutter/material.dart';
import 'order_confirm_page.dart';

class PaymentPage extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final int total;

  const PaymentPage({
    super.key,
    required this.items,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    const String paymentMethod = 'COD'; // có thể mở rộng Momo, ZaloPay...

    // ===== THÔNG TIN THUÊ =====
    final DateTime rentStart = DateTime.now();
    final int rentDays = 3;
    final DateTime rentEnd = rentStart.add(Duration(days: rentDays));

    /// ===== FIX QUAN TRỌNG =====
    /// - Clone items để tránh mutate dữ liệu gốc
    /// - Đảm bảo mỗi item đều có `id`
    /// - Đảm bảo kiểu Map<String, dynamic>
    final List<Map<String, dynamic>> safeItems = items.map((item) {
      return {
        'id': item['id'] ?? '', // ⭐ BẮT BUỘC để Invoice không crash
        'name': item['name'] ?? '',
        'size': item['size'] ?? '',
        'quantity': item['quantity'] ?? 1,
        'price': item['price'] ?? 0,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Thanh toán"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== TỔNG TIỀN =====
            Text(
              "Tổng tiền: $total đ",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Thời gian thuê: $rentDays ngày",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            // ===== DANH SÁCH SẢN PHẨM =====
            const Text(
              "Sản phẩm thuê",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                itemCount: safeItems.length,
                itemBuilder: (context, index) {
                  final item = safeItems[index];
                  return ListTile(
                    title: Text(item['name']),
                    subtitle: Text(
                      'Size: ${item['size']} | SL: ${item['quantity']}',
                    ),
                    trailing: Text(
                      '${item['price']} đ/ngày',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ===== NÚT THANH TOÁN =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderConfirmPage(
                        paymentStatus: 'paid',
                        paymentMethod: paymentMethod,

                        // 🔥 TRUYỀN DỮ LIỆU ĐÃ ĐƯỢC FIX
                        items: safeItems,
                        total: total,
                        rentStart: rentStart,
                        rentEnd: rentEnd,
                        rentDays: rentDays,
                      ),
                    ),
                  );
                },
                child: const Text("XÁC NHẬN THANH TOÁN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
