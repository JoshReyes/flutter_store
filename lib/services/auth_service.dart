import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final Uri _registerUri = Uri.parse('${dotenv.env['backend_url']}/register');
  final Uri _loginUri = Uri.parse('${dotenv.env['backend_url']}/login');

  Future<bool> register(String email, String password) async {
    final response = await http.post(
      _registerUri,
      headers: {'Content-Type': 'application/json', 'X-API-Key': dotenv.env['X-API-Key'] ?? ''},
      body: jsonEncode({
        'username': email,
        'password': password,
      }),
    );

    return response.statusCode == 201;
  }

  Future<String?> login(String email, String password) async {
    final response = await http.post(
      _loginUri,
      headers: {'Content-Type': 'application/json', 'X-API-Key': dotenv.env['X-API-Key'] ?? ''},
      body: jsonEncode({
        'username': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']['token'] as String?;
    }

    return null;
  }
}
