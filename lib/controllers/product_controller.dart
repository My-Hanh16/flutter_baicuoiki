import '../models/product.dart';
import '../models/invoice_model.dart';
import '../services/product_service.dart';

class ProductController {
  final ProductService _service = ProductService();

  // ===== CODE CŨ (GIỮ NGUYÊN) =====
  Future<List<Product>> getProducts() {
    return _service.fetchProducts();
  }

  /// 🔥 FIX Ở ĐÂY – KHÔNG PHÁ CẤU TRÚC
  Future<List<Product>> getAvailableProducts() async {
    try {
      final products = await _service.fetchProducts();

      // 🔒 an toàn tuyệt đối: available null / thiếu field
      return products.where((p) => p.available == true).toList();
    } catch (e, s) {
      // log để debug, không làm crash app
      print('❌ getAvailableProducts error: $e');
      print(s);

      // trả về list rỗng để UI KHÔNG BỊ TREO
      return <Product>[];
    }
  }

  // =====================================================
  // ===== CODE MỚI (KHÔNG ẢNH HƯỞNG CODE CŨ) =====
  // =====================================================

  /// Kiểm tra sản phẩm hiện tại có đang được thuê hay không
  bool isProductCurrentlyRented({
    required String productId,
    required List<InvoiceModel> invoices,
  }) {
    final now = DateTime.now();

    for (final invoice in invoices) {
      if (invoice.rentalStatus != RentalStatus.renting) continue;

      final start = invoice.rentStart;
      final end = invoice.rentEnd;

      if (end.isBefore(start)) continue;
      if (now.isBefore(start) || now.isAfter(end)) continue;

      final items = invoice.items;
      if (items.isEmpty) continue;

      final found = items.any((item) {
        final id = item['id']?.toString() ?? '';
        return id == productId;
      });

      if (found) return true;
    }

    return false;
  }

  /// Kiểm tra sản phẩm có bị thuê trùng theo khoảng ngày chọn
  bool isProductRentedInRange({
    required String productId,
    required DateTime start,
    required DateTime end,
    required List<InvoiceModel> invoices,
  }) {
    if (end.isBefore(start)) return false;

    for (final invoice in invoices) {
      if (invoice.rentalStatus != RentalStatus.renting) continue;

      final invoiceStart = invoice.rentStart;
      final invoiceEnd = invoice.rentEnd;

      if (invoiceEnd.isBefore(invoiceStart)) continue;

      final bool overlap =
          invoiceStart.isBefore(end) && invoiceEnd.isAfter(start);

      if (!overlap) continue;

      final items = invoice.items;
      if (items.isEmpty) continue;

      final found = items.any((item) {
        final id = item['id']?.toString() ?? '';
        return id == productId;
      });

      if (found) return true;
    }

    return false;
  }
}
