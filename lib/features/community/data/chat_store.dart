import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/api_client.dart';
import 'package:gogether/features/auth/presentation/data/auth_service.dart';
import '../../home/domain/go_group.dart';
import '../domain/chat_message.dart';
import 'owned_go_store.dart';

/// Penyimpanan & sinkronisasi pesan room chat tiap GO dengan database Laravel.
class ChatStore {
  ChatStore._();

  static final Map<String, ValueNotifier<List<ChatMessage>>> _rooms =
      <String, ValueNotifier<List<ChatMessage>>>{};

  static void reset() {
    _rooms.clear();
  }

  static List<ChatMessage> _defaultHeaderMessages(GoGroup group) {
    final now = DateTime.now();
    return [
      ChatMessage(
        text: 'Selamat datang di ${group.name}. Diskusikan detail barang, '
            'biaya, dan pembayaran langsung dengan admin.',
        sentAt: now,
        isSystem: true,
      ),
      ChatMessage(
        text: 'Pembayaran dilakukan langsung dengan admin dan berada di '
            'luar tanggung jawab GOGether.',
        sentAt: now,
        isSystem: true,
      ),
      if (!OwnedGoStore.isOwner(group))
        ChatMessage(
          text: 'Halo semua! Selamat datang di ${group.name}. Kalau ada '
              'pertanyaan soal barang atau biaya, tanya di sini ya.',
          sentAt: now,
          isAdmin: true,
          senderName: group.seller,
        ),
    ];
  }

  static ValueNotifier<List<ChatMessage>> room(GoGroup group) {
    final notifier = _rooms.putIfAbsent(
      group.name,
      () => ValueNotifier<List<ChatMessage>>(_defaultHeaderMessages(group)),
    );
    if (group.id != null) {
      fetchFromServer(group);
    }
    return notifier;
  }

  /// Ambil riwayat pesan asli dari database Laravel
  static Future<void> fetchFromServer(GoGroup group) async {
    if (group.id == null) return;
    try {
      if (AuthService.currentUserId == null) {
        await AuthService.syncCurrentUserState();
      }
      final res = await ApiClient.dio.get('/go-groups/${group.id}/messages');
      final rawList = res.data is Map ? res.data['messages'] : null;
      if (rawList is List) {
        final myId = AuthService.currentUserId;
        final serverMsgs = rawList.map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          final senderId = int.tryParse('${m['user_id']}');
          final userMap = m['user'] is Map ? m['user'] as Map : null;
          final senderName = userMap?['name']?.toString() ?? 'Anggota';
          final isMine = myId != null && senderId == myId;
          final isAdmin = senderName.toLowerCase() == group.seller.toLowerCase();
          final sentAt = DateTime.tryParse('${m['created_at']}')?.toLocal() ??
              DateTime.now();

          return ChatMessage(
            text: (m['body'] ?? '').toString(),
            sentAt: sentAt,
            isMine: isMine,
            isAdmin: isAdmin,
            senderName: isMine ? null : senderName,
          );
        }).toList();

        final notifier = _rooms.putIfAbsent(
          group.name,
          () => ValueNotifier<List<ChatMessage>>([]),
        );
        notifier.value = [
          ..._defaultHeaderMessages(group),
          ...serverMsgs,
        ];
      }
    } catch (_) {}
  }

  /// Kirim pesan teks ke database Laravel
  static Future<void> send(
    GoGroup group,
    String text, {
    bool asAdmin = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _append(
      group,
      ChatMessage(
        text: trimmed,
        sentAt: DateTime.now(),
        isMine: true,
        isAdmin: asAdmin,
      ),
    );

    if (group.id != null) {
      try {
        await ApiClient.dio.post(
          '/go-groups/${group.id}/messages',
          data: {'body': trimmed},
        );
        await fetchFromServer(group);
      } catch (_) {}
    }
  }

  /// Kirim foto (mis. bukti transfer) dengan keterangan opsional.
  static Future<void> sendPhoto(
    GoGroup group,
    Uint8List bytes,
    String caption, {
    bool asAdmin = false,
  }) async {
    final trimmed = caption.trim();
    _append(
      group,
      ChatMessage(
        text: trimmed,
        sentAt: DateTime.now(),
        isMine: true,
        isAdmin: asAdmin,
        imageBytes: bytes,
      ),
    );

    if (group.id != null) {
      try {
        final formData = FormData.fromMap({
          if (trimmed.isNotEmpty) 'body': trimmed,
          'image': MultipartFile.fromBytes(bytes, filename: 'chat_photo.jpg'),
        });
        await ApiClient.dio.post(
          '/go-groups/${group.id}/messages',
          data: formData,
        );
      } catch (_) {}
    }
  }

  static void _append(GoGroup group, ChatMessage message) {
    final notifier = _rooms.putIfAbsent(
      group.name,
      () => ValueNotifier<List<ChatMessage>>(_defaultHeaderMessages(group)),
    );
    notifier.value = [...notifier.value, message];
  }
}