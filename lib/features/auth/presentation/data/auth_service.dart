import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gogether/core/api_client.dart';

class AuthService {
  // Register akun baru
  static Future<dynamic> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await ApiClient.dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final token = response.data['token'];
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
      }

      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Gagal mendaftar. Periksa koneksi server.';
    }
  }

  // Login user
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      final token = response.data['token'];
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
      }

      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Email atau password salah.';
    }
  }

  // Logout user
  static Future<void> logout() async {
    try {
      await ApiClient.dio.post('/logout');
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}