import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'payment_method_page.dart';
import '../models/product.dart';
import '../utils/currency_formatter.dart';

class OrderInfoPage extends StatefulWidget {
  final Product product;
  final String selectedSize;

  const OrderInfoPage({
    super.key,
    required this.product,
    required this.selectedSize,
  });

  @override
  State<OrderInfoPage> createState() => _OrderInfoPageState();
}

class _OrderInfoPageState extends State<OrderInfoPage> {
  DateTime? startDate;
  DateTime? endDate;

  static const int deposit = 300000;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  // ===== LOGIC =====
  int get rentalDays {
    if (startDate == null || endDate == null) return 0;
    final days = endDate!.difference(startDate!).inDays + 1;
    return days > 0 ? days : 0;
  }

  int get rentalFee => rentalDays == 0 ? 0 : widget.product.price * rentalDays;

  int get total => rentalDays == 0 ? 0 : rentalFee + deposit;

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  // ===== UI =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      appBar: AppBar(
        backgroundColor: Colors.grey.shade200,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Thông tin đơn hàng'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _card(
                      title: 'Thông tin người nhận',
                      child: Column(
                        children: [
                          /// ===== NAME =====
                          _inputField(
                            controller: nameController,
                            label: 'Họ và tên',
                            icon: Icons.person,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Vui lòng nhập họ tên';
                              }
                              final reg =
                                  RegExp(r'^[A-Za-zÀ-ỹ]+(\s+[A-Za-zÀ-ỹ]+)+$');
                              if (!reg.hasMatch(v.trim())) {
                                return 'Họ tên không hợp lệ';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          /// ===== PHONE =====
                          _inputField(
                            controller: phoneController,
                            label: 'Số điện thoại',
                            icon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Vui lòng nhập số điện thoại';
                              }
                              final reg = RegExp(r'^(0[3|5|7|8|9])[0-9]{8}$');
                              if (!reg.hasMatch(v.trim())) {
                                return 'Số điện thoại không hợp lệ';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          /// ===== ADDRESS =====
                          _inputField(
                            controller: addressController,
                            label: 'Địa chỉ giao hàng',
                            icon: Icons.location_on,
                            maxLines: 2,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Vui lòng nhập địa chỉ';
                              }
                              if (v.trim().length < 10) {
                                return 'Địa chỉ quá ngắn';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// ===== PRODUCT =====
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text('Size: ${widget.selectedSize}',
                              style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 6),
                          Text(
                            '${CurrencyFormatter.vnd(widget.product.price)} / ngày',
                            style: const TextStyle(
                                color: Colors.red,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// ===== RENT TIME =====
                    _card(
                      title: 'Thời gian thuê',
                      child: Column(
                        children: [
                          _dateField(
                            label: 'Ngày bắt đầu',
                            value: startDate,
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 30)),
                              );
                              if (picked != null) {
                                setState(() {
                                  startDate = picked;
                                  endDate = null;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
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
                                      lastDate: startDate!
                                          .add(const Duration(days: 30)),
                                    );
                                    if (picked != null) {
                                      setState(() => endDate = picked);
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// ===== FOOTER =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                _priceRow('Tiền thuê', rentalFee),
                _priceRow('Tiền cọc', deposit),
                const Divider(height: 20),
                _priceRow('Tổng thanh toán', total, isTotal: true),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: (rentalDays == 0)
                        ? null
                        : () {
                            if (!_formKey.currentState!.validate()) return;
                            if (startDate == null || endDate == null) return;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PaymentMethodPage(
                                  rentalFee: rentalFee,
                                  deposit: deposit,
                                  total: total,
                                  rentalDays: rentalDays,
                                  items: [
                                    {
                                      'id': widget.product.id,
                                      'name': widget.product.name,
                                      'price': widget.product.price,
                                      'size': widget.selectedSize,
                                      'quantity': 1,
                                    }
                                  ],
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
                    child:
                        const Text('TIẾP TỤC', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== WIDGETS =====
  Widget _priceRow(String label, int value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text('$value đ',
            style: isTotal
                ? const TextStyle(
                    color: Colors.red,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)
                : null),
      ],
    );
  }

  Widget _card({String? title, required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
      controller:
          TextEditingController(text: value == null ? '' : _formatDate(value)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
