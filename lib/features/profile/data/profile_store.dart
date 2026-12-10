  import 'package:flutter/foundation.dart';

  /// Data profil user yang dipakai di beberapa halaman.
  class ProfileStore {
    ProfileStore._();

    static final ValueNotifier<String> name = ValueNotifier<String>('Caca');

    static final ValueNotifier<bool> notificationsEnabled =
        ValueNotifier<bool>(true);

    /// true bila nama sudah diisi user (Sign up / Pengaturan akun).
    static bool _customized = false;

    static void setName(String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      name.value = trimmed;
      _customized = true;
    }

    /// Dipakai saat Sign in (belum ada akun sungguhan): bila nama belum
    /// pernah diisi, ambil dari bagian depan email, mis. budi@x.com -> Budi.
    static void suggestNameFromEmail(String email) {
      if (_customized) return;
      final local = email.split('@').first.trim();
      if (local.isEmpty) return;
      name.value = local[0].toUpperCase() + local.substring(1);
    }
  }
