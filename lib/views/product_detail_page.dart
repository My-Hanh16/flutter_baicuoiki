import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:readmore/readmore.dart';

import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/invoice_service.dart';
import '../controllers/product_controller.dart';
import '../auth/login_widget.dart';
import '../pages/order_info_cart_page.dart';
import '../utils/currency_formatter.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;
  String selectedSize = '';
  bool _isAdding = false;
  int currentIndex = 0;
  bool _isRented = false;

  final CartService _cartService = CartService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final InvoiceService _invoiceService = InvoiceService();
  final ProductController _productController = ProductController();

  late final PageController _pageController;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    if (widget.product.sizes.isNotEmpty) {
      selectedSize = widget.product.sizes.first;
    }

    _startAutoSlide();
    _loadRentalStatus();
  }

  void _startAutoSlide() {
    if (widget.product.displayImages.length <= 1) return;

    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) return;

      int nextPage = currentIndex + 1;
      if (nextPage >= widget.product.displayImages.length) nextPage = 0;

      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadRentalStatus() async {
    try {
      final invoices = await _invoiceService.getRentingInvoices();
      final rented = _productController.isProductCurrentlyRented(
        productId: widget.product.id,
        invoices: invoices,
      );
      if (mounted) setState(() => _isRented = rented);
    } catch (_) {}
  }

  bool get isLoggedIn => _auth.currentUser != null;
  bool get canRent => widget.product.available && !_isRented;

  void _requireLogin() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => LoginWidget(
        onLoginSuccess: () {
          Navigator.pop(ctx);
          setState(() {});
        },
      ),
    );
  }

  Future<void> _addToCart() async {
    if (!isLoggedIn) return _requireLogin();
    if (_isAdding || !canRent) return;

    if (selectedSize.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn kích thước')),
      );
      return;
    }

    setState(() => _isAdding = true);

    try {
      await _cartService.addToCart(
        product: widget.product,
        size: selectedSize,
        quantity: quantity,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🛒 Đã thêm vào giỏ hàng'),
          backgroundColor: Colors.green,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  void _rentNow() {
    if (!isLoggedIn) return _requireLogin();
    if (!canRent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sản phẩm đang được thuê')),
      );
      return;
    }

    if (selectedSize.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn kích thước')),
      );
      return;
    }

    final image = widget.product.displayImages.isNotEmpty
        ? widget.product.displayImages.first
        : '';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderInfoCartPage(
          items: [
            {
              'id': widget.product.id,
              'name': widget.product.name,
              'price': widget.product.price,
              'quantity': quantity,
              'size': selectedSize,
              'image': image,
            },
          ],
          customerName: '',
          customerPhone: '',
          customerAddress: '',
        ),
      ),
    );
  }

  /// ===== UI CARD (KHÔNG ẢNH HƯỞNG LOGIC) =====
  Widget _sectionCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Hh DRESS UP",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ===== IMAGE SLIDER =====
            SizedBox(
              height: 420,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: p.displayImages.length,
                    onPageChanged: (i) => setState(() => currentIndex = i),
                    itemBuilder: (_, i) => Image.network(
                      p.displayImages[i],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  if (p.displayImages.length > 1)
                    Positioned(
                      bottom: 12,
                      child: Row(
                        children: List.generate(
                          p.displayImages.length,
                          (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: currentIndex == i ? 10 : 8,
                            height: currentIndex == i ? 10 : 8,
                            decoration: BoxDecoration(
                              color: currentIndex == i
                                  ? Colors.white
                                  : Colors.white54,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// ===== INFO =====
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${CurrencyFormatter.vnd(p.price)}/ngày',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: canRent
                                    ? Colors.green.shade100
                                    : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                canRent ? 'Còn hàng' : 'Đang thuê',
                                style: TextStyle(
                                  color: canRent ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// ===== DESCRIPTION =====
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mô tả',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ReadMoreText(
                          p.description,
                          trimLines: 2,
                          trimMode: TrimMode.Line,
                          trimCollapsedText: ' Xem thêm',
                          trimExpandedText: ' Thu gọn',
                          style: const TextStyle(
                            height: 1.6,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          moreStyle: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                          lessStyle: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      /// ===== BOTTOM BAR =====
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: canRent && !_isAdding ? _addToCart : null,
                label: _isAdding
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('THÊM VÀO GIỎ'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.flash_on),
                onPressed: canRent ? _rentNow : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF7392B),
                ),
                label: const Text('THUÊ NGAY'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
