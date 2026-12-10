import 'package:gogether/core/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_store.dart';

class ProfileService {
  /// Ambil profil user yang sedang login dari Laravel (/api/user)
  static Future<void> syncProfile() async {
    try {
      final response = await ApiClient.dio.get('/user');
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data;

      if (data is Map && data['name'] != null) {
        ProfileStore.setName(data['name'].toString());
      }
    } catch (_) {
      // Tetap gunakan data lokal di ProfileStore jika offline
    }
  }

  /// Simpan perubahan nama panggilan ke backend
  static Future<bool> updateName(String newName) async {
    ProfileStore.setName(newName);
    try {
      await ApiClient.dio.put('/user/profile', data: {'name': newName});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Logout dari Laravel & hapus token lokal
  static Future<void> logout() async {
    try {
      await ApiClient.dio.post('/logout');
    } catch (_) {
      // Abaikan error jaringan saat logout
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    }
  }
}