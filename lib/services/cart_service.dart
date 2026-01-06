import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  /// ===============================
  /// ➕ ADD TO CART (GỘP THEO PRODUCT + SIZE)
  /// ===============================
  Future<void> addToCart({
    required Product product,
    required String size,
    required int quantity,
  }) async {
    final userId = uid;
    if (userId == null) return;

    final itemsRef = _db.collection('carts').doc(userId).collection('items');

    // 🔍 kiểm tra đã tồn tại product + size chưa
    final query = await itemsRef
        .where('productId', isEqualTo: product.id)
        .where('size', isEqualTo: size)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      // ✅ đã có → tăng số lượng
      final doc = query.docs.first;
      final int currentQty = (doc.data()['quantity'] ?? 1) as int;

      await doc.reference.update({
        'quantity': currentQty + quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // ❌ chưa có → tạo mới
      await itemsRef.add({
        // ⚠️ id = productId (dùng cho invoice)
        'id': product.id,
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'image': product.image,
        'size': size,
        'quantity': quantity,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// ===============================
  /// 🛒 STREAM DANH SÁCH GIỎ HÀNG
  /// ===============================
  Stream<QuerySnapshot<Map<String, dynamic>>> getCartItems() {
    final userId = uid;
    if (userId == null) {
      return const Stream.empty();
    }

    return _db
        .collection('carts')
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// ===============================
  /// 🔢 BADGE – ĐẾM SỐ ITEM
  /// ===============================
  Stream<int> cartCountStream() {
    final userId = uid;
    if (userId == null) {
      return Stream.value(0);
    }

    return _db
        .collection('carts')
        .doc(userId)
        .collection('items')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// ===============================
  /// ❌ XOÁ 1 ITEM
  /// ===============================
  Future<void> removeItem(String docId) async {
    final userId = uid;
    if (userId == null) return;

    await _db
        .collection('carts')
        .doc(userId)
        .collection('items')
        .doc(docId)
        .delete();
  }

  /// ===============================
  /// 🚪 XOÁ TOÀN BỘ GIỎ HÀNG
  /// ===============================
  Future<void> clearCart() async {
    final userId = uid;
    if (userId == null) return;

    final batch = _db.batch();
    final snapshot =
        await _db.collection('carts').doc(userId).collection('items').get();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit(); // 🚀 nhanh + an toàn
  }

  /// ===============================
  /// 💰 TỔNG TIỀN GIỎ HÀNG
  /// ===============================
  Stream<int> totalPriceStream() {
    final userId = uid;
    if (userId == null) {
      return Stream.value(0);
    }

    return _db
        .collection('carts')
        .doc(userId)
        .collection('items')
        .snapshots()
        .map((snapshot) {
      int total = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final int price = (data['price'] ?? 0) as int;
        final int quantity = (data['quantity'] ?? 1) as int;

        total += price * quantity;
      }

      return total;
    });
  }

  /// ===============================
  /// ➕➖ UPDATE SỐ LƯỢNG
  /// ===============================
  Future<void> updateQuantity(String docId, int newQuantity) async {
    final userId = uid;
    if (userId == null) return;

    final docRef =
        _db.collection('carts').doc(userId).collection('items').doc(docId);

    if (newQuantity <= 0) {
      await docRef.delete();
    } else {
      await docRef.update({
        'quantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
