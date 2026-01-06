import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'package:flutter/foundation.dart';

class ProductService {
  static const String apiUrl =
      'https://695cd4f179f2f34749d5fc67.mockapi.io/products';

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        // ❗ Không throw để tránh async crash
        debugPrint('HTTP error: ${response.statusCode}');
        return [];
      }

      final decodedBody = utf8.decode(response.bodyBytes);
      final dynamic jsonData = jsonDecode(decodedBody);

      if (jsonData is! List) {
        debugPrint('Invalid API format: expected List');
        return [];
      }

      final List<Product> products = [];

      for (final e in jsonData) {
        if (e is! Map<String, dynamic>) continue;

        final map = Map<String, dynamic>.from(e);

        // ✅ MockAPI id luôn là string
        map['id'] = e['id']?.toString() ?? '';

        try {
          products.add(Product.fromJson(map));
        } catch (err) {
          // ❗ Log item lỗi nhưng không crash
          debugPrint('Product parse error: $err');
          continue;
        }
      }

      return products;
    } catch (e) {
      // ❗ CỰC KỲ QUAN TRỌNG: KHÔNG throw trên Web
      debugPrint('Fetch products failed: $e');
      return [];
    }
  }
}
