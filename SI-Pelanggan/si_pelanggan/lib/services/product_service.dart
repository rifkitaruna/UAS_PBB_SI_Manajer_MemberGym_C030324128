import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class ProductService {
  ProductService({String? baseUrl}) : _baseUrl = baseUrl ?? (kIsWeb ? 'http://localhost:8000/api' : 'http://10.0.2.2:8000/api');

  final String _baseUrl;
  static const _tokenKey = 'auth_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products'),
        headers: await _headers(),
      );
      if (response.statusCode != 200) {
        return <Product>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Product>[];
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products/search?q=$query'),
        headers: await _headers(),
      );
      if (response.statusCode != 200) {
        return <Product>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Product>[];
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products/category/$category'),
        headers: await _headers(),
      );
      if (response.statusCode != 200) {
        return <Product>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Product>[];
    }
  }

  Future<Product?> getProductDetail(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products/$id'),
        headers: await _headers(),
      );
      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Product.fromJson(decoded['data'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
