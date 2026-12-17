import 'package:dio/dio.dart';
import 'package:gogether/core/api_client.dart';
import 'package:gogether/features/community/data/chat_store.dart';
import 'package:gogether/features/community/data/joined_go_store.dart';
import 'package:gogether/features/community/data/owned_go_store.dart';
import 'package:gogether/features/community/data/seller_status_store.dart';
import 'package:gogether/features/home/domain/go_group.dart';

class AuthService {
  static int? currentUserId;

  static void _clearSessionStores() {
    currentUserId = null;
    SellerStatusStore.reset();
    OwnedGoStore.reset();
    JoinedGoStore.reset();
    ChatStore.reset();
  }

  static String? _extractToken(Map<String, dynamic> rawData) {
    final nested = rawData['data'] is Map ? rawData['data'] as Map : const {};
    final token = rawData['token'] ??
        rawData['access_token'] ??
        nested['token'] ??
        nested['access_token'];
    return token?.toString();
  }

  static void _applyPayload(dynamic raw) {
    if (raw is! Map) return;
    final userMap = raw['user'] is Map ? raw['user'] as Map : raw;
    if (userMap['id'] != null) {
      currentUserId = int.tryParse('${userMap['id']}');
    }

    final isSeller = raw['is_seller'] == true ||
        userMap['is_seller'] == true ||
        userMap['seller_application'] != null;
    if (isSeller) {
      SellerStatusStore.markRegistered();
    } else {
      SellerStatusStore.reset();
    }

    final rawOwned = raw['owned_groups'] ?? userMap['owned_groups'];
    if (rawOwned is List) {
      OwnedGoStore.setAll(
        rawOwned
            .map((g) => GoGroup.fromJson(Map<String, dynamic>.from(g as Map)))
            .toList(),
      );
    }

    final rawJoined = raw['joined_groups'] ?? userMap['joined_groups'];
    if (rawJoined is List) {
      JoinedGoStore.reset();
      for (final g in rawJoined) {
        JoinedGoStore.join(
          GoGroup.fromJson(Map<String, dynamic>.from(g as Map)),
        );
      }
    }
  }

  /// Sinkronkan status seller, GO milik user, & GO yang diikuti dari GET /api/me
  static Future<void> syncCurrentUserState() async {
    try {
      final res = await ApiClient.dio.get('/me');
      _applyPayload(res.data);
    } catch (_) {}
  }

  /// Dipakai SplashGate: terapkan data dari GET /api/me yang sudah diambil.
  static void applyPayloadFromServer(dynamic raw) => _applyPayload(raw);

  // Register akun baru
  static Future<dynamic> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      _clearSessionStores();

      final response = await ApiClient.dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final rawData = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final token = _extractToken(rawData);
      if (token != null && token.isNotEmpty) {
        await ApiClient.setToken(token);
      }
      _applyPayload(rawData);

      return rawData;
    } on DioException catch (e) {
      final errData = e.response?.data is Map ? e.response?.data as Map : {};
      throw errData['message']?.toString() ??
          'Gagal mendaftar. Periksa koneksi server.';
    }
  }

  // Login user
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    try {
      _clearSessionStores();

      final response = await ApiClient.dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      final rawData = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final token = _extractToken(rawData);
      if (token != null && token.isNotEmpty) {
        await ApiClient.setToken(token);
      }
      _applyPayload(rawData);

      return rawData;
    } on DioException catch (e) {
      final errData = e.response?.data is Map ? e.response?.data as Map : {};
      throw errData['message']?.toString() ?? 'Email atau password salah.';
    }
  }

  // Logout user
  static Future<void> logout() async {
    try {
      await ApiClient.dio.post('/logout');
    } catch (_) {}
    _clearSessionStores();
    await ApiClient.setToken(null);
  }
}