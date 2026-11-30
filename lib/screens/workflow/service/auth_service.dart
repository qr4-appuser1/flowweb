import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService extends GetxService {
  static const String _baseUrl =
      'https://15eqk0d8b2.execute-api.ap-south-1.amazonaws.com';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<dynamic> signup({
    required String companyName,
    required String companyEmail,
    required String companyPhone,
    required String password,
    required String country,
    required String state,
    required String city,
    required String address,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/CompanySignup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "company_name": companyName,
        "company_email": companyEmail,
        "company_phone": companyPhone,
        "password": password,
        "country": country,
        "state": state,
        "city": city,
        "address": address,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return decoded;
    } else {
      throw Exception(
          decoded['message'] ?? 'Signup failed (${response.statusCode})');
    }
  }

  Future<dynamic> login({
    required String companyId,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/CompanyLogin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "company_id": companyId,
        "password": password,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['data'] != null) {
      final data = decoded['data'];
      await _storage.write(key: 'access_token', value: data['access_token']);
      await _storage.write(
          key: 'token_type', value: data['token_type'] ?? 'Bearer');
      await _storage.write(key: 'company_id', value: data['company_id']);
      await _storage.write(key: 'company_name', value: data['company_name']);
      return data;
    } else {
      throw Exception(decoded['message'] ?? 'Invalid Company ID or Password');
    }
  }

  Future<String?> getToken() async => await _storage.read(key: 'access_token');

  Future<void> logout() async => await _storage.deleteAll();
}