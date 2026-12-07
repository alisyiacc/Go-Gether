import 'dart:typed_data';

import 'package:flutter/foundation.dart';

/// Foto profil GO yang diatur admin (in-memory), kunci = nama GO.
class GoAvatarStore {
  GoAvatarStore._();

  static final ValueNotifier<Map<String, Uint8List>> photos =
      ValueNotifier<Map<String, Uint8List>>(<String, Uint8List>{});

  static Uint8List? of(String goName) => photos.value[goName];

  static void set(String goName, Uint8List bytes) {
    photos.value = {...photos.value, goName: bytes};
  }

  static void remove(String goName) {
    final next = {...photos.value}..remove(goName);
    photos.value = next;
  }
}
