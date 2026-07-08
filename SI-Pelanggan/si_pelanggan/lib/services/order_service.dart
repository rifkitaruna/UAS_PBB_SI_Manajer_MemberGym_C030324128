import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';

class OrderService {
  OrderService({String? baseUrl}) : _baseUrl = baseUrl ?? (kIsWeb ? 'http://localhost:8000/api' : 'http://10.0.2.2:8000/api');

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

  Future<List<Order>> fetchMyOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders'),
        headers: await _headers(auth: true),
      );
      if (response.statusCode != 200) {
        return <Order>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Order>[];
    }
  }

  Future<List<Order>> fetchAllOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders/admin/all'),
        headers: await _headers(auth: true),
      );
      if (response.statusCode != 200) {
        return <Order>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Order>[];
    }
  }

  Future<Order?> createOrder({
    required List<Map<String, dynamic>> items,
    required String deliveryAddress,
    required String phoneNumber,
    String notes = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/orders'),
        headers: await _headers(auth: true),
        body: jsonEncode({
          'items': items,
          'delivery_address': deliveryAddress,
          'phone_number': phoneNumber,
          'notes': notes,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Order.fromJson(decoded['data'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/orders/$orderId/status'),
        headers: await _headers(auth: true),
        body: jsonEncode({'status': status}),
      );

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/orders/$orderId/cancel'),
        headers: await _headers(auth: true),
      );

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
