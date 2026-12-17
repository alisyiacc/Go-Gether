import 'package:gogether/core/api_client.dart';
import '../domain/go_group.dart';
import '../domain/popup_event.dart';
import 'home_mock_data.dart';

class HomeService {
  /// Ambil daftar Pop-Up Events dari Laravel
  static Future<List<PopupEvent>> fetchPopupEvents() async {
    try {
      final response = await ApiClient.dio.get('/popup-events');
      final raw = response.data;
      final List<dynamic> list = raw is List
          ? raw
          : (raw is Map && raw['events'] is List
              ? raw['events']
              : (raw is Map && raw['data'] is List ? raw['data'] : []));

      if (list.isEmpty) return HomeMockData.events;

      return List.generate(
        list.length,
        (i) => PopupEvent.fromJson(
          Map<String, dynamic>.from(list[i] as Map),
          index: i,
        ),
      );
    } catch (_) {
      return HomeMockData.events;
    }
  }

  /// Ambil daftar Top GO Groups dari Laravel
  static Future<List<GoGroup>> fetchTopGroups() async {
    try {
      final response = await ApiClient.dio.get('/go-groups');
      final raw = response.data;
      final List<dynamic> list = raw is List
          ? raw
          : (raw is Map && raw['groups'] is List
              ? raw['groups']
              : (raw is Map && raw['data'] is List ? raw['data'] : []));

      if (list.isEmpty) return HomeMockData.topGroups;

      return List.generate(
        list.length,
        (i) => GoGroup.fromJson(
          Map<String, dynamic>.from(list[i] as Map),
          rank: i + 1,
        ),
      );
    } catch (_) {
      return HomeMockData.topGroups;
    }
  }
}