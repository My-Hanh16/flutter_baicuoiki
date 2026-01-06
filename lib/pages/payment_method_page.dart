import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/currency_formatter.dart';
import 'invoice_page.dart';

class PaymentMethodPage extends StatefulWidget {
  final int rentalFee;
  final int deposit;
  final int total;
  final int rentalDays;
  final List<Map<String, dynamic>> items;
  final DateTime startDate;
  final DateTime endDate;
  final String customerName;
  final String customerPhone;
  final String customerAddress;

  const PaymentMethodPage({
    super.key,
    required this.rentalFee,
    required this.deposit,
    required this.total,
    required this.rentalDays,
    required this.items,
    required this.startDate,
    required this.endDate,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
  });

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

/// ================= INFO ROW =================
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _InfoRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  String selectedMethod = '';
  bool _loading = false;

  /// ================= VIETQR =================
  String _generateVietQrUrl() {
    return 'https://img.vietqr.io/image/'
        'MB-616102004-compact.png'
        '?amount=${widget.total}'
        '&addInfo=${Uri.encodeComponent('Thanh toán thuê đồ')}'
        '&accountName=${Uri.encodeComponent('Hh DRESS UP')}';
  }

  /// ================= SUCCESS DIALOG =================
  Future<void> _showPaymentSuccessDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.check_circle, color: Colors.green, size: 70),
              SizedBox(height: 12),
              Text(
                'Thanh toán thành công',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              CircularProgressIndicator(strokeWidth: 2),
              SizedBox(height: 10),
              Text(
                'Đang tạo hóa đơn...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= BANK QR =================
  void _showBankQrDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Quét mã để thanh toán',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Image.network(
                    _generateVietQrUrl(),
                    width: 220,
                    height: 220,
                  ),
                ),
                const SizedBox(height: 16),
                const _InfoRow(label: 'Ngân hàng', value: 'MB Bank'),
                const _InfoRow(
                    label: 'Số tài khoản', value: '616102004', bold: true),
                const _InfoRow(label: 'Chủ tài khoản', value: 'Hh DRESS UP'),
                const SizedBox(height: 14),
                Text(
                  CurrencyFormatter.vnd(widget.total),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmPayment();
                    },
                    child: const Text(
                      'TÔI ĐÃ CHUYỂN KHOẢN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Thanh toán sau'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// ================= CONFIRM PAYMENT =================
  Future<void> _confirmPayment() async {
    if (_loading || selectedMethod.isEmpty) return;
    setState(() => _loading = true);

    // Hiện dialog thành công
    _showPaymentSuccessDialog();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'Bạn chưa đăng nhập';

      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      final invoiceRef = firestore.collection('invoices').doc();

      batch.set(invoiceRef, {
        'userId': user.uid,
        'customerName': widget.customerName,
        'phone': widget.customerPhone,
        'address': widget.customerAddress,
        'items': widget.items,
        'rentStart': Timestamp.fromDate(widget.startDate),
        'rentEnd': Timestamp.fromDate(widget.endDate),
        'rentDays': widget.rentalDays,
        'rentalFee': widget.rentalFee,
        'deposit': widget.deposit,
        'total': widget.total,
        'paymentMethod': selectedMethod,
        'isPaid': selectedMethod == 'bank',
        'rentalStatus': 'renting',
        'createdAt': Timestamp.now(),
      });

      for (final item in widget.items) {
        final productId = item['id'];
        if (productId == null) continue;

        batch.set(
          firestore.collection('products').doc(productId.toString()),
          {
            'available': false,
            'rentingUntil': Timestamp.fromDate(widget.endDate),
          },
          SetOptions(merge: true),
        );
      }

      await Future.delayed(const Duration(seconds: 2)); // UX delay
      await batch.commit();

      if (!mounted) return;
      Navigator.pop(context); // đóng dialog
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InvoicePage(invoiceId: invoiceRef.id),
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phương thức thanh toán'),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Thông tin đơn hàng',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Khách hàng', value: widget.customerName),
                  _InfoRow(label: 'SĐT', value: widget.customerPhone),
                  _InfoRow(label: 'Địa chỉ', value: widget.customerAddress),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              child: Column(
                children: [
                  _InfoRow(
                      label: 'Tiền thuê',
                      value: CurrencyFormatter.vnd(widget.rentalFee)),
                  _InfoRow(
                      label: 'Tiền cọc',
                      value: CurrencyFormatter.vnd(widget.deposit)),
                  const Divider(),
                  _InfoRow(
                    label: 'Tổng thanh toán',
                    value: CurrencyFormatter.vnd(widget.total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _card(
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'cod',
                    groupValue: selectedMethod,
                    title: const Text('Thanh toán khi nhận hàng'),
                    onChanged: (v) => setState(() => selectedMethod = v!),
                  ),
                  RadioListTile<String>(
                    value: 'bank',
                    groupValue: selectedMethod,
                    title: const Text('Chuyển khoản ngân hàng (VietQR)'),
                    onChanged: (v) {
                      setState(() => selectedMethod = v!);
                      _showBankQrDialog();
                    },
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: selectedMethod == 'cod' && !_loading
                    ? _confirmPayment
                    : null,
                child: const Text(
                  'XÁC NHẬN ĐẶT HÀNG',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
