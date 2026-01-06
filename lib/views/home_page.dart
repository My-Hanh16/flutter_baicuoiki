import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../controllers/product_controller.dart';
import '../models/product.dart';
import '../auth/login_widget.dart';
import 'widgets/cart_badge.dart';
import 'product_detail_page.dart';
import 'search_page.dart';
import '../utils/currency_formatter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductController controller = ProductController();
  late Future<List<Product>> _productsFuture;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _bannerTimer;

  String selectedCategory = 'all';

  final List<Map<String, dynamic>> categories = [
    {'id': 'all', 'name': 'Tất cả', 'icon': Icons.apps},
    {'id': 'MEO STORE', 'name': 'MEO STORE', 'icon': Icons.store},
    {'id': 'KOALIFY', 'name': 'KOALIFY', 'icon': Icons.storefront},
    {'id': 'STELLA BUI', 'name': 'STELLA BUI', 'icon': Icons.local_mall},
    {'id': 'L SEOUL', 'name': 'L SEOUL', 'icon': Icons.star},
    {'id': '21SIX ', 'name': '21SIX', 'icon': Icons.favorite},
    {'id': 'RECHIC ', 'name': 'RECHIC', 'icon': Icons.favorite},
  ];

  final List<String> banners = [
    "Anh/banner1.png",
    "Anh/banner2.png",
    "Anh/banner3.png",
  ];

  final Color accentColor = Colors.red.shade600;

  @override
  void initState() {
    super.initState();
    _productsFuture = controller.getAvailableProducts();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_pageController.hasClients) return;
      _currentPage = (_currentPage + 1) % banners.length;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  bool _isLoggedIn() => FirebaseAuth.instance.currentUser != null;

  void showLoginPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: LoginWidget(
          onLoginSuccess: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 238, 237, 237),
        elevation: 1,
        title: const Text(
          "Hh DRESS UP",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          CartBadge(
            onTap: () {
              if (!_isLoggedIn()) {
                showLoginPopup(context);
                return;
              }
              Navigator.pushNamed(context, '/cart');
            },
          ),
          _buildAccountAction(),
        ],
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// SEARCH
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchPage()),
                  );
                },
                child: Container(
                  height: 33,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Tìm kiếm trang phục...",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      Icon(Icons.search, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ),

            /// BANNER
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _pageController,
                itemCount: banners.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(banners[i], fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            /// ================= DANH MỤC =================
            const SizedBox(height: 8),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Danh mục",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 77,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final bool isSelected = selectedCategory == cat['id'];

                      return InkWell(
                        borderRadius: BorderRadius.circular(40),
                        onTap: () {
                          setState(() {
                            selectedCategory = cat['id'];
                          });
                        },
                        child: AnimatedScale(
                          scale: isSelected ? 1.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          child: Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.red.shade100
                                      : Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: Colors.red.withOpacity(0.25),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          )
                                        ]
                                      : [],
                                ),
                                child: Icon(
                                  cat['icon'],
                                  size: 22,
                                  color: isSelected
                                      ? Colors.red.shade700
                                      : Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 72,
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? Colors.red.shade700
                                        : Colors.black,
                                  ),
                                  child: Text(
                                    cat['name'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Danh sách trang phục",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 8),

            /// PRODUCT GRID
            FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final products = selectedCategory == 'all'
                    ? snapshot.data!
                    : snapshot.data!
                        .where((p) => p.category == selectedCategory)
                        .toList();

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemBuilder: (_, i) => _productCard(context, products[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ================= PRODUCT CARD =================
  Widget _productCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        if (!_isLoggedIn()) {
          showLoginPopup(context);
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(
                      product.image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),

                  /// 🔥 THƯƠNG HIỆU
                  Text(
                    product.category,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// 🔥 GIÁ
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: CurrencyFormatter.vnd(product.price),
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: ' / ngày',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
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
    );
  }

  /// ================= ACCOUNT =================
  Widget _buildAccountAction() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return IconButton(
        icon: const Icon(Icons.person_outline),
        onPressed: () => showLoginPopup(context),
      );
    }

    return PopupMenuButton<String>(
      icon: const Icon(Icons.account_circle),
      onSelected: (v) async {
        if (v == 'logout') {
          await FirebaseAuth.instance.signOut();
          if (mounted) setState(() {});
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          enabled: false,
          child:
              Text("Tài khoản", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 18),
              SizedBox(width: 8),
              Text("Đăng xuất"),
            ],
          ),
        ),
      ],
    );
  }

  Drawer _buildDrawer() {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.black),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_circle, color: Colors.white, size: 48),
                const SizedBox(height: 8),
                Text(
                  user?.email ?? 'Khách',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
