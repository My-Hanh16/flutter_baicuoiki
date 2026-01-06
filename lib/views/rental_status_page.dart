import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RentalStatusPage extends StatelessWidget {
  final String status; // renting | returned
  final String title;

  const RentalStatusPage({
    super.key,
    required this.status,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    print('CURRENT UID: ${user?.uid}');

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('invoices')
            .where('userId', isEqualTo: user?.uid)
            .where('rentalStatus', isEqualTo: status)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Không có đơn nào'),
            );
          }

          final invoices = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: invoices.length,
            itemBuilder: (context, index) {
              final data = invoices[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.checkroom),
                  title: Text(
                    data['customerName'] ?? 'Khách hàng',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SĐT: ${data['phone'] ?? ''}'),
                      Text('Tổng tiền: ${data['total']} đ'),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(
                      status == 'renting' ? 'Đang thuê' : 'Đã trả',
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor:
                        status == 'renting' ? Colors.orange : Colors.green,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
