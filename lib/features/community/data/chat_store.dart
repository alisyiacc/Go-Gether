import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../home/domain/go_group.dart';
import '../domain/chat_message.dart';

/// Penyimpanan sementara (in-memory) isi room chat tiap GO.
/// Ganti dengan backend / layanan chat saat siap rilis.
class ChatStore {
  ChatStore._();

  static final Map<String, ValueNotifier<List<ChatMessage>>> _rooms =
      <String, ValueNotifier<List<ChatMessage>>>{};

  /// Daftar pesan untuk GO tertentu. Room baru langsung berisi
  /// pengumuman selamat datang.
  static ValueNotifier<List<ChatMessage>> room(GoGroup group) {
    return _rooms.putIfAbsent(group.name, () {
      final now = DateTime.now();
      return ValueNotifier<List<ChatMessage>>([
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
      ]);
    });
  }

  static void send(GoGroup group, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _append(
      group,
      ChatMessage(text: trimmed, sentAt: DateTime.now(), isMine: true),
    );
  }

  /// Kirim foto (mis. bukti transfer) dengan keterangan opsional.
  static void sendPhoto(GoGroup group, Uint8List bytes, String caption) {
    _append(
      group,
      ChatMessage(
        text: caption.trim(),
        sentAt: DateTime.now(),
        isMine: true,
        imageBytes: bytes,
      ),
    );
  }

  static void _append(GoGroup group, ChatMessage message) {
    final notifier = room(group);
    notifier.value = [...notifier.value, message];
  }
}
