import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/account.dart';

class AuthService {
  static String? _token;

  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api/auth';
    }

    return 'http://localhost:5000/api/auth';
  }

  static Map<String, String> get authorizationHeaders {
    final token = _token;
    return token == null ? {} : {'Authorization': 'Bearer $token'};
  }

  static Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _authenticate('/register', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  static Future<Account> login({
    required String email,
    required String password,
  }) {
    return _authenticate('/login', {
      'email': email,
      'password': password,
    });
  }

  static Future<Account> _authenticate(
    String endpoint,
    Map<String, String> credentials,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(credentials),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(data['message'] ?? 'Unable to sign in');
    }

    final accountData = data['data'] as Map<String, dynamic>;
    final token = accountData['token'] as String;
    _token = token;
    return Account.fromJson(accountData);
  }

  static Future<void> logout() async {
    final token = _token;
    if (token == null) return;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode != 200) {
        throw Exception('Unable to sign out. Please try again.');
      }
    } finally {
      _token = null;
    }
  }
}
