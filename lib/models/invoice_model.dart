import 'package:cloud_firestore/cloud_firestore.dart';

// ===== ENUM TRẠNG THÁI THUÊ =====
enum RentalStatus {
  renting, // đang thuê
  returned, // đã trả
  overdue, // quá hạn
}

class InvoiceModel {
  final String id;
  final String userId;

  /// ===== CUSTOMER =====
  final String customerName;
  final String phone;
  final String address;

  final List<Map<String, dynamic>> items;

  /// ===== THANH TOÁN =====
  final int total;
  final int rentalFee;
  final int deposit;
  final String paymentMethod;
  final bool isPaid;
  final DateTime createdAt;

  /// ===== THUÊ =====
  final DateTime rentStart;
  final DateTime rentEnd;
  final int rentDays;
  final DateTime? returnDate;
  final RentalStatus rentalStatus;

  InvoiceModel({
    required this.id,
    required this.userId,
    required this.customerName,
    this.phone = '',
    this.address = '',
    required this.items,
    required this.rentalFee,
    required this.deposit,
    required this.total,
    required this.paymentMethod,
    required this.createdAt,
    required this.rentStart,
    required this.rentEnd,
    required this.rentDays,
    this.returnDate,
    this.isPaid = false,
    this.rentalStatus = RentalStatus.renting,
  });

  // ===== TO MAP (LƯU FIRESTORE) =====
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'items': items,
      'rentalFee': rentalFee,
      'deposit': deposit,
      'total': total,
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,

      // ✅ Firestore chuẩn
      'createdAt': Timestamp.fromDate(createdAt),
      'rentStart': Timestamp.fromDate(rentStart),
      'rentEnd': Timestamp.fromDate(rentEnd),
      'rentDays': rentDays,
      'returnDate': returnDate != null ? Timestamp.fromDate(returnDate!) : null,
      'rentalStatus': rentalStatus.name,
    };
  }

  // ===== FROM FIRESTORE (AN TOÀN DATA CŨ) =====
  factory InvoiceModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    DateTime _parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return DateTime.tryParse(v.toString()) ?? DateTime.now();
    }

    int _parseInt(dynamic v) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    RentalStatus _parseStatus(dynamic v) {
      if (v is String) {
        return RentalStatus.values.firstWhere(
          (e) => e.name == v,
          orElse: () => RentalStatus.renting,
        );
      }
      return RentalStatus.renting;
    }

    final rentStart = _parseDate(data['rentStart']);
    final rentEndRaw = _parseDate(data['rentEnd']);
    final rentEnd = rentEndRaw.isBefore(rentStart) ? rentStart : rentEndRaw;

    return InvoiceModel(
      id: doc.id,
      userId: data['userId']?.toString() ?? '',
      customerName: data['customerName']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      items: (data['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      rentalFee: _parseInt(data['rentalFee']),
      deposit: _parseInt(data['deposit']),
      total: _parseInt(data['total']),
      paymentMethod: data['paymentMethod']?.toString() ?? '',
      isPaid: data['isPaid'] == true,
      createdAt: _parseDate(data['createdAt']),
      rentStart: rentStart,
      rentEnd: rentEnd,
      rentDays: _parseInt(data['rentDays']),
      returnDate:
          data['returnDate'] != null ? _parseDate(data['returnDate']) : null,
      rentalStatus: _parseStatus(data['rentalStatus']),
    );
  }

  // ===== TIỆN ÍCH =====
  bool get isRenting => rentalStatus == RentalStatus.renting;

  bool get isReturned => rentalStatus == RentalStatus.returned;

  bool get isOverdue =>
      rentalStatus == RentalStatus.renting && DateTime.now().isAfter(rentEnd);

  int get actualRentDays {
    final end = returnDate ?? DateTime.now();
    final days = end.difference(rentStart).inDays + 1;
    return days < 1 ? 1 : days;
  }
}
