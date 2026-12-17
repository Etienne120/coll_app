import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/account.dart';
import 'api_config.dart';

class AuthService {
  static String? _token;

  static String get baseUrl => '${ApiConfig.baseUrl}/api/auth';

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
    return _authenticate('/login', {'email': email, 'password': password});
  }

  static Future<Account> _authenticate(
    String endpoint,
    Map<String, String> credentials,
  ) async {
    late final http.Response response;
    try {
      response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(credentials),
      );
    } on http.ClientException {
      throw Exception(
        'Could not reach the API at $baseUrl. Confirm the backend is running '
        'on port 5000, then reload the app.',
      );
    }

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
