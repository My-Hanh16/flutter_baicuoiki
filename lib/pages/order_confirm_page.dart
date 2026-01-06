import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderConfirmPage extends StatefulWidget {
  final String paymentMethod;
  final String paymentStatus;

  // 🔥 dữ liệu từ PaymentPage
  final List<Map<String, dynamic>> items;
  final int total;
  final DateTime rentStart;
  final DateTime rentEnd;
  final int rentDays;

  const OrderConfirmPage({
    super.key,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.items,
    required this.total,
    required this.rentStart,
    required this.rentEnd,
    required this.rentDays,
  });

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage> {
  bool _created = false;

  @override
  void initState() {
    super.initState();

    if (widget.paymentStatus == 'paid') {
      _createInvoice();
    }
  }

  Future<void> _createInvoice() async {
    if (_created || widget.paymentStatus != 'paid') return;
    _created = true;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('❌ User chưa đăng nhập');
      return;
    }

    final invoiceId = const Uuid().v4();
    final now = DateTime.now();

    /// ===== LÀM SẠCH ITEMS (BẮT BUỘC) =====
    final List<Map<String, dynamic>> safeItems = [];

    for (final item in widget.items) {
      final productId = item['id'];

      if (productId == null || productId.toString().isEmpty) {
        debugPrint('❌ Item thiếu product id, skip: $item');
        continue;
      }

      safeItems.add({
        'id': productId,
        'name': item['name'],
        'size': item['size'],
        'quantity': item['quantity'] ?? 1,
        'price': item['price'] ?? 0,
      });
    }

    if (safeItems.isEmpty) {
      debugPrint('❌ Không có item hợp lệ → không tạo invoice');
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('invoices')
          .doc(invoiceId)
          .set({
        // ===== CHUNG =====
        'id': invoiceId,
        'userId': user.uid,
        'customerName': 'Khách hàng',
        'items': safeItems,
        'total': widget.total,

        // ===== THANH TOÁN =====
        'paymentMethod': widget.paymentMethod,
        'isPaid': true,
        'createdAt': Timestamp.fromDate(now),

        // ===== THUÊ =====
        'rentStart': Timestamp.fromDate(widget.rentStart),
        'rentEnd': Timestamp.fromDate(widget.rentEnd),
        'rentDays': widget.rentDays,
        'rentalStatus': 'renting',
        'returnDate': null,
      });

      // 👉 quay về trang chủ sau 2s
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.popUntil(context, (route) => route.isFirst);
      });
    } catch (e) {
      debugPrint('❌ Tạo invoice lỗi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.paymentStatus != 'paid') {
      return const Scaffold(
        body: Center(child: Text('Chưa thanh toán')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng thành công'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 16),
            const Text(
              'Thanh toán thành công 🎉',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Hóa đơn thuê đã được tạo'),
            const SizedBox(height: 4),
            Text(
              'Thời gian thuê: ${widget.rentDays} ngày',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text('Đang quay về trang chủ...'),
          ],
        ),
      ),
    );
  }
}
