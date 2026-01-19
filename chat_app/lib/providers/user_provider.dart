import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserProvider with ChangeNotifier {
  String? role;
  String? email;

  Future<void> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('http://192.168.1.108:5000/signin'), //192.168.0.5
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        this.email = email;
        role = data['role'];
        notifyListeners();
      } else {
        throw Exception(data['message']);
      }
    } else {
      throw Exception('Failed to sign in');
    }
  }

  void logout() {
    email = null;
    role = null;
    notifyListeners();
  }
}
