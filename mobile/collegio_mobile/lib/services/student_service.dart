import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/student.dart';
import 'auth_service.dart';

class StudentService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api/students';
    }

    return 'http://localhost:5000/api/students';
  }

  // GET
  static Future<List<Student>> getStudents() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: AuthService.authorizationHeaders,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return (data['data'] as List)
          .map((item) => Student.fromJson(item))
          .toList();
    }

    throw Exception('Failed to load students');
  }

  // POST
  static Future<void> addStudent(
      String name, String email, String phone) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        ...AuthService.authorizationHeaders,
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
          jsonDecode(response.body)['message'] ??
              'Failed to register student');
    }
  }

  // PUT
  static Future<void> updateStudent(
      int id, String name, String email, String phone) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
        ...AuthService.authorizationHeaders,
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update student');
    }
  }

  // PATCH
  static Future<void> patchStudent(
      int id, String phone) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
        ...AuthService.authorizationHeaders,
      },
      body: jsonEncode({'phone': phone}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to change phone number');
    }
  }

  // DELETE
  static Future<void> deleteStudent(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: AuthService.authorizationHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete student');
    }
  }
}