import 'package:flutter/material.dart';
import 'payment_method_page.dart';
import '../utils/currency_formatter.dart';

class OrderInfoCartPage extends StatefulWidget {
  final List<Map<String, dynamic>> items;

  final String customerName;
  final String customerPhone;
  final String customerAddress;

  const OrderInfoCartPage({
    super.key,
    required this.items,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
  });

  @override
  State<OrderInfoCartPage> createState() => _OrderInfoCartPageState();
}

class _OrderInfoCartPageState extends State<OrderInfoCartPage> {
  DateTime? startDate;
  DateTime? endDate;

  static const int deposit = 300000;

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController addressController;

  String? nameError;
  String? phoneError;
  String? addressError;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.customerName);
    phoneController = TextEditingController(text: widget.customerPhone);
    addressController = TextEditingController(text: widget.customerAddress);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  int get rentalDays {
    if (startDate == null || endDate == null) return 0;
    return endDate!.difference(startDate!).inDays + 1;
  }

  int get rentalFee {
    if (rentalDays == 0) return 0;
    int sum = 0;
    for (final item in widget.items) {
      final price = (item['price'] as num?)?.toInt() ?? 0;
      final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
      sum += price * quantity * rentalDays;
    }
    return sum;
  }

  int get totalPayment => rentalDays == 0 ? 0 : rentalFee + deposit;

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin đơn hàng')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                /// ===== THÔNG TIN NGƯỜI NHẬN =====
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin người nhận',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _input(
                        controller: nameController,
                        label: 'Họ và tên',
                        icon: Icons.person,
                        errorText: nameError,
                      ),
                      const SizedBox(height: 8),
                      _input(
                        controller: phoneController,
                        label: 'Số điện thoại',
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        errorText: phoneError,
                      ),
                      const SizedBox(height: 8),
                      _input(
                        controller: addressController,
                        label: 'Địa chỉ giao hàng',
                        icon: Icons.location_on,
                        maxLines: 2,
                        errorText: addressError,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                /// ===== SẢN PHẨM =====
                const Text(
                  'Sản phẩm thuê',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...widget.items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: _cardDecoration(),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            item['image'] ?? '',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Size: ${item['size']} | SL: ${item['quantity']}',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${item['price']} đ/ngày',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// ===== THỜI GIAN THUÊ =====
                const Text(
                  'Thời gian thuê',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _dateField(
                  label: 'Ngày bắt đầu',
                  value: startDate,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      setState(() {
                        startDate = picked;
                        endDate = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                _dateField(
                  label: 'Ngày kết thúc',
                  value: endDate,
                  enabled: startDate != null,
                  onTap: startDate == null
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: startDate!,
                            firstDate: startDate!,
                            lastDate: startDate!.add(const Duration(days: 30)),
                          );
                          if (picked != null) {
                            setState(() => endDate = picked);
                          }
                        },
                ),
              ],
            ),
          ),

          /// ===== FOOTER (APP THƯƠNG MẠI) =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 6),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      _priceRow(
                        'Tiền thuê',
                        CurrencyFormatter.vnd(rentalFee),
                      ),
                      const SizedBox(height: 6),
                      _priceRow(
                        'Tiền cọc',
                        CurrencyFormatter.vnd(deposit),
                        valueColor: Colors.orange,
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tổng thanh toán',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.vnd(totalPayment),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: rentalDays == 0
                        ? null
                        : () {
                            setState(() {
                              nameError = nameController.text.trim().isEmpty
                                  ? 'Vui lòng nhập họ tên'
                                  : null;
                              phoneError =
                                  phoneController.text.trim().length < 9
                                      ? 'Số điện thoại không hợp lệ'
                                      : null;
                              addressError =
                                  addressController.text.trim().isEmpty
                                      ? 'Vui lòng nhập địa chỉ'
                                      : null;
                            });

                            if (nameError != null ||
                                phoneError != null ||
                                addressError != null) return;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PaymentMethodPage(
                                  rentalFee: rentalFee,
                                  deposit: deposit,
                                  total: totalPayment,
                                  rentalDays: rentalDays,
                                  items: widget.items,
                                  startDate: startDate!,
                                  endDate: endDate!,
                                  customerName: nameController.text.trim(),
                                  customerPhone: phoneController.text.trim(),
                                  customerAddress:
                                      addressController.text.trim(),
                                ),
                              ),
                            );
                          },
                    child: const Text('TIẾP TỤC'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ===== WIDGET PHỤ =====

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      );

  Widget _priceRow(
    String label,
    String value, {
    Color valueColor = Colors.black,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[700])),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        errorText: errorText,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
    return TextField(
      readOnly: true,
      enabled: enabled,
      onTap: onTap,
      controller: TextEditingController(
        text: value == null ? '' : _formatDate(value),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Chọn ngày',
        suffixIcon: const Icon(Icons.calendar_month),
        filled: true,
        fillColor: enabled ? Colors.grey[100] : Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
