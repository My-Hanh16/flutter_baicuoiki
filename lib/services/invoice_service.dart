import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/invoice_model.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ ĐÃ CÓ

class InvoiceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔹 Lấy tất cả hóa đơn (admin / debug)
  Future<List<InvoiceModel>> getAllInvoices() async {
    final snapshot = await _db
        .collection('invoices')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => InvoiceModel.fromDoc(doc)).toList();
  }

  /// 🔹 Lấy hóa đơn của 1 user
  Future<List<InvoiceModel>> getInvoicesByUser(String userId) async {
    final snapshot = await _db
        .collection('invoices')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => InvoiceModel.fromDoc(doc)).toList();
  }

  /// 🔹 Lấy các đơn đang thuê (rentalStatus = renting)
  Future<List<InvoiceModel>> getRentingInvoices() async {
    final snapshot = await _db
        .collection('invoices')
        .where('rentalStatus', isEqualTo: RentalStatus.renting.name)
        .get();

    return snapshot.docs.map((doc) => InvoiceModel.fromDoc(doc)).toList();
  }

  /// 🔹 Tạo hóa đơn thuê mới
  Future<void> createInvoice(InvoiceModel invoice) async {
    final user = FirebaseAuth.instance.currentUser; // ✅ THÊM

    await _db.collection('invoices').add({
      ...invoice.toMap(), // ✅ GIỮ NGUYÊN
      'userId': user!.uid, // ✅ THÊM DUY NHẤT 1 FIELD
    });
  }

  /// 🔹 Đánh dấu đã trả đồ
  Future<void> markAsReturned({
    required String invoiceId,
  }) async {
    await _db.collection('invoices').doc(invoiceId).update({
      'rentalStatus': RentalStatus.returned.name,
      'returnDate': Timestamp.fromDate(DateTime.now()),
    });
  }
}
