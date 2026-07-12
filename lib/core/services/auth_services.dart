/*import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String id;
  final String name;
  final String email;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class AuthService {
  final String baseUrl = AppConstants.baseUrl;

  // ─────────────────────────────────────────
  // LOGIN
  // ─────────────────────────────────────────
  Future<AppUser> loginUser(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/login"),
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: {
              "email": email,
              "password": password,
            },
          )
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } on SocketException {
      throw 'No internet connection';
    } on TimeoutException {
      throw 'Connection timed out, please try again';
    } on FormatException {
      throw 'Invalid server response';
    }
  }

  // ─────────────────────────────────────────
  // REGISTER
  // ─────────────────────────────────────────
  Future<AppUser> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String birthdate,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/register"),
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: {
              "name": name,
              "email": email,
              "password": password,
              "phone": phone,
              "gender": gender,
              "birthdate": birthdate,
            },
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw 'No internet connection';
    } on TimeoutException {
      throw 'Connection timed out, please try again';
    } on FormatException {
      throw 'Invalid server response';
    }
  }

  // ─────────────────────────────────────────
  // HANDLE RESPONSE (مشترك بين login و register)
  // ─────────────────────────────────────────
  Future<AppUser> _handleResponse(http.Response response) async {
    
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token'] ?? '');

      return AppUser.fromJson(data['user']);
    } else {
      throw data['message'] ?? 'Something went wrong';
    }
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ─────────────────────────────────────────
  // GET TOKEN
  // ─────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ─────────────────────────────────────────
  // IS LOGGED IN
  // ─────────────────────────────────────────
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}*/
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String id;
  final String name;
  final String email;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class AuthService {
  final String baseUrl = AppConstants.baseUrl;

  // ─────────────────────────────────────────
  // LOGIN
  // ─────────────────────────────────────────
  Future<AppUser> loginUser(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/login"),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/x-www-form-urlencoded",
            },
            body: {
              "login": email,
              "password": password,
            },
          )
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } on SocketException {
      throw 'No internet connection';
    } on TimeoutException {
      throw 'Connection timed out, please try again';
    } on FormatException {
      throw 'Invalid server response';
    }
  }

  // ─────────────────────────────────────────
  // REGISTER
  // ─────────────────────────────────────────
  Future<AppUser> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String birthdate,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/register"),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/x-www-form-urlencoded",
            },
            body: {
              "name": name,
              "email": email,
              "password": password,
              "phone": phone,
              "gender": gender,
              "birthdate": birthdate,
            },
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw 'No internet connection';
    } on TimeoutException {
      throw 'Connection timed out, please try again';
    } on FormatException {
      throw 'Invalid server response';
    }
  }

  // ─────────────────────────────────────────
  // HANDLE RESPONSE
  // ─────────────────────────────────────────
  Future<AppUser> _handleResponse(http.Response response) async {
    print('=== STATUS: ${response.statusCode}');
    print('=== BODY: ${response.body}');

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 || response.statusCode == 201) {
      final token = data['token'];

      if (token == null || token.toString().isEmpty) {
        throw 'Token missing from server response';
      }
      

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      return AppUser.fromJson(data['data']);
    } else {
      throw data['message'] ?? 'Something went wrong';
    }
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.remove('token');

}



  // ─────────────────────────────────────────
  // GET TOKEN
  // ─────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ─────────────────────────────────────────
  // IS LOGGED IN
  // ─────────────────────────────────────────
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}