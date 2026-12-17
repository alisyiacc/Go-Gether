import 'package:flutter/foundation.dart';

import '../../home/domain/go_group.dart';

/// GO yang dibuat / dimiliki user setelah mendaftar jadi seller.
/// Pemilik GO otomatis menjadi admin grup itu.
class OwnedGoStore {
  OwnedGoStore._();

  static final ValueNotifier<List<GoGroup>> owned =
      ValueNotifier<List<GoGroup>>(<GoGroup>[]);

  static bool isOwner(GoGroup group) {
    if (group.id != null) {
      return owned.value.any((g) => g.id == group.id);
    }
    return owned.value.any((g) => g.name == group.name);
  }

  static void add(GoGroup group) {
    if (isOwner(group)) return;
    owned.value = [...owned.value, group];
  }

  static void setAll(List<GoGroup> groups) {
    owned.value = groups;
  }

  static void reset() {
    owned.value = <GoGroup>[];
  }
}