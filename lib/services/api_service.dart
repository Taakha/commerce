import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  const ApiService();

  static final Uri productsUri = Uri.parse('https://api.bcommerce.ug/products');

  Future<List<Product>> fetchProducts() async {
    final response = await http
        .get(productsUri)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Product request failed (HTTP ${response.statusCode}).');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('The products API returned invalid JSON.');
    }

    final List<dynamic> productData;
    if (decoded is List) {
      productData = decoded;
    } else if (decoded is Map && decoded['products'] is List) {
      productData = decoded['products'] as List<dynamic>;
    } else if (decoded is Map && decoded['data'] is List) {
      productData = decoded['data'] as List<dynamic>;
    } else {
      throw const FormatException(
        'The products API response did not contain a product list.',
      );
    }

    return productData.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'The products API returned an invalid item.',
        );
      }
      return Product.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }
}
