import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/invoice_model.dart';
import '../utils/currency_formatter.dart';

class InvoicePage extends StatelessWidget {
  final String invoiceId;

  const InvoicePage({super.key, required this.invoiceId});

  static final Set<String> _updatedOverdue = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Hóa đơn'),
        centerTitle: true,
        backgroundColor: const Color(0xFFEEEDED),
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('invoices')
            .doc(invoiceId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Không tìm thấy hóa đơn'));
          }

          final invoice = InvoiceModel.fromDoc(snapshot.data!);

          /// ===== AUTO OVERDUE =====
          if (invoice.rentalStatus == RentalStatus.renting &&
              DateTime.now().isAfter(invoice.rentEnd) &&
              !_updatedOverdue.contains(invoiceId)) {
            _updatedOverdue.add(invoiceId);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              FirebaseFirestore.instance
                  .collection('invoices')
                  .doc(invoiceId)
                  .update({'rentalStatus': RentalStatus.overdue.name});
            });
          }

          /// ===== STATUS =====
          Color statusBg;
          Color statusText;
          String statusLabel;

          switch (invoice.rentalStatus) {
            case RentalStatus.returned:
              statusBg = Colors.green.shade100;
              statusText = Colors.green;
              statusLabel = 'ĐÃ TRẢ';
              break;
            case RentalStatus.overdue:
              statusBg = Colors.red.shade100;
              statusText = Colors.red;
              statusLabel = 'QUÁ HẠN';
              break;
            default:
              statusBg = Colors.orange.shade100;
              statusText = Colors.orange;
              statusLabel = 'ĐANG THUÊ';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ===== HEADER =====
                    const Center(
                      child: Text(
                        'Hh DRESS UP',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'HÓA ĐƠN THUÊ TRANG PHỤC',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),

                    const Divider(height: 32),

                    /// ===== CUSTOMER INFO =====
                    _row('Mã đơn', invoice.id),
                    _row('Khách hàng', invoice.customerName),

                    if (invoice.phone.isNotEmpty)
                      _row('Số điện thoại', invoice.phone),

                    if (invoice.address.isNotEmpty)
                      _rowMultiline('Địa chỉ', invoice.address),

                    const SizedBox(height: 8),

                    _row('Ngày tạo', _formatDate(invoice.createdAt)),
                    _row(
                      'Thời gian thuê',
                      '${_formatDate(invoice.rentStart)} → ${_formatDate(invoice.rentEnd)}',
                    ),

                    if (invoice.returnDate != null)
                      _row('Ngày trả', _formatDate(invoice.returnDate!)),

                    const SizedBox(height: 16),

                    /// ===== STATUS =====
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusText,
                          ),
                        ),
                      ),
                    ),

                    const Divider(height: 32),

                    /// ===== ITEMS =====
                    const Text(
                      'CHI TIẾT ĐƠN HÀNG',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    ...invoice.items.map((item) {
                      final price = (item['price'] as num?)?.toInt() ?? 0;
                      final qty = (item['quantity'] as num?)?.toInt() ?? 1;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['name'] ?? ''),
                                  Text(
                                    'Size: ${item['size']} | SL: $qty',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${CurrencyFormatter.vnd(price)} / ngày',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 24),

                    /// ===== PRICE =====
                    _row(
                      'Tiền thuê',
                      CurrencyFormatter.vnd(invoice.rentalFee),
                    ),
                    _row(
                      'Tiền cọc',
                      CurrencyFormatter.vnd(invoice.deposit),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _row(
                        'TỔNG TIỀN',
                        CurrencyFormatter.vnd(invoice.total),
                        isBold: true,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// ===== PAYMENT =====
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: invoice.isPaid
                            ? Colors.green.shade100
                            : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          invoice.isPaid ? 'ĐÃ THANH TOÁN' : 'CHỜ THANH TOÁN',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                invoice.isPaid ? Colors.green : Colors.orange,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// ===== RETURN =====
                    if ((invoice.rentalStatus == RentalStatus.renting ||
                            invoice.rentalStatus == RentalStatus.overdue) &&
                        invoice.isPaid)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final firestore = FirebaseFirestore.instance;
                            final batch = firestore.batch();

                            batch.update(
                              firestore.collection('invoices').doc(invoiceId),
                              {
                                'rentalStatus': RentalStatus.returned.name,
                                'returnDate': Timestamp.now(),
                              },
                            );

                            for (final item in invoice.items) {
                              final productId = item['id'];
                              if (productId == null) continue;

                              batch.update(
                                firestore
                                    .collection('products')
                                    .doc(productId.toString()),
                                {
                                  'available': true,
                                  'rentingUntil': null,
                                },
                              );
                            }

                            await batch.commit();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Trả đồ thành công'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('XÁC NHẬN TRẢ ĐỒ'),
                        ),
                      ),

                    const SizedBox(height: 12),

                    /// ===== HOME =====
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/home',
                            (_) => false,
                          );
                        },
                        child: const Text('VỀ TRANG CHỦ'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Widget _row(String left, String right, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(left, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              right,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowMultiline(String left, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(left, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              right,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
