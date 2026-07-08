import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/member.dart';

class MemberService {
  MemberService({String? baseUrl}) : _baseUrl = baseUrl ?? (kIsWeb ? 'http://localhost:8000/api' : 'http://10.0.2.2:8000/api');

  final String _baseUrl;
  static const _tokenKey = 'auth_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenKey);
      return;
    }
    await prefs.setString(_tokenKey, token);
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

  Future<List<Member>> fetchMembers() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/customers'),
        headers: await _headers(auth: true),
      );
      if (response.statusCode != 200) {
        return <Member>[];
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final items = decoded['data'] as List<dynamic>? ?? <dynamic>[];
      return items.map((item) => Member.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Member>[];
    }
  }

  Future<Member?> login(String usernameOrEmail, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: await _headers(),
        body: jsonEncode({'login': usernameOrEmail, 'password': password}),
      );

      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final token = decoded['token']?.toString();
      if (token == null || token.isEmpty) {
        return null;
      }

      await _saveToken(token);
      return Member.fromJson(decoded['user'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Member?> register(Member member) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: await _headers(),
        body: jsonEncode({
          'username': member.username,
          'name': member.name,
          'alamat': member.address,
          'email': member.email,
          'no_hp': member.phone,
          'password': member.password,
          'password_confirmation': member.password,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Member.fromJson(decoded['user'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Member?> fetchMe() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/me'),
      headers: await _headers(auth: true),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat profil');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Member.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<bool> updateMe({
    required String name,
    required String address,
    required String phone,
    required String email,
    required String password,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'alamat': address,
      'no_hp': phone,
      'email': email,
    };
    if (password.trim().isNotEmpty) {
      body['password'] = password;
    }

    final response = await http.put(
      Uri.parse('$_baseUrl/me'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    );

    return response.statusCode == 200;
  }

  Future<bool> updateCustomer(String id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/customers/$id'),
      headers: await _headers(auth: true),
      body: jsonEncode(data),
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteCustomer(String id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/customers/$id'),
      headers: await _headers(auth: true),
    );

    return response.statusCode == 200;
  }

  Future<Member?> addCustomer(Member member) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/customers'),
      headers: await _headers(auth: true),
      body: jsonEncode({
        'username': member.username,
        'name': member.name,
        'alamat': member.address,
        'email': member.email,
        'no_hp': member.phone,
        'password': member.password,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      return null;
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Member.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await http.post(
      Uri.parse('$_baseUrl/logout'),
      headers: await _headers(auth: true),
    );
    await _saveToken(null);
  }
}