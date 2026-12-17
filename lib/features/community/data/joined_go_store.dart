import 'package:flutter/foundation.dart';

import '../../../../core/api_client.dart';
import '../../home/domain/go_group.dart';

/// Penyimpanan GO yang diikuti user.
class JoinedGoStore {
  JoinedGoStore._();

  static final ValueNotifier<List<GoGroup>> joined =
      ValueNotifier<List<GoGroup>>(<GoGroup>[]);

  static bool isJoined(GoGroup group) =>
      joined.value.any((g) => g.name == group.name);

  static void join(GoGroup group) {
    if (isJoined(group)) return;
    joined.value = [...joined.value, group];
  }

  static Future<void> leave(GoGroup group) async {
    joined.value = joined.value.where((g) => g.name != group.name).toList();
    if (group.id != null) {
      try {
        await ApiClient.dio.post('/go-groups/${group.id}/leave');
      } catch (_) {}
    }
  }

  static void reset() {
    joined.value = <GoGroup>[];
  }
}