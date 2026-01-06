import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../views/rental_status_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Cá nhân')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          children: [
            // ===== HEADER =====
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person, size: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.email ?? 'Chưa đăng nhập',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Khách hàng'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ===== QUẢN LÝ THUÊ =====
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  profileItem(
                    icon: Icons.receipt_long,
                    title: 'Đơn thuê của tôi',
                    onTap: () {
                      Navigator.pushNamed(context, '/my-invoices');
                    },
                  ),
                  profileItem(
                    icon: Icons.access_time,
                    title: 'Đang thuê',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RentalStatusPage(
                            status: 'renting',
                            title: 'Đang thuê',
                          ),
                        ),
                      );
                    },
                  ),
                  profileItem(
                    icon: Icons.assignment_turned_in,
                    title: 'Đã trả',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RentalStatusPage(
                            status: 'returned', // ✅ FIX Ở ĐÂY
                            title: 'Đã trả',
                          ),
                        ),
                      );
                    },
                  ),
                  profileItem(
                    icon: Icons.payments,
                    title: 'Hoàn tiền cọc',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ===== TÀI KHOẢN =====
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  profileItem(
                    icon: Icons.location_on,
                    title: 'Địa chỉ nhận đồ',
                  ),
                  profileItem(
                    icon: Icons.person_outline,
                    title: 'Thông tin cá nhân',
                  ),
                  profileItem(
                    icon: Icons.notifications,
                    title: 'Thông báo',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ===== HỖ TRỢ =====
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  profileItem(
                    icon: Icons.help_outline,
                    title: 'Trung tâm trợ giúp',
                  ),
                  profileItem(
                    icon: Icons.phone,
                    title: 'Liên hệ cửa hàng',
                  ),
                  profileItem(
                    icon: Icons.description,
                    title: 'Điều khoản thuê',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== LOGOUT =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
                child: const Text('Đăng xuất'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===== ITEM DÙNG CHUNG (SHOPEE STYLE) =====
Widget profileItem({
  required IconData icon,
  required String title,
  VoidCallback? onTap,
}) {
  return ListTile(
    leading: Icon(icon, color: Colors.pink),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
