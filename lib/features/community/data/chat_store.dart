import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../home/domain/go_group.dart';
import '../domain/chat_message.dart';
import 'owned_go_store.dart';

/// Penyimpanan sementara (in-memory) isi room chat tiap GO.
/// Ganti dengan backend / layanan chat saat siap rilis.
class ChatStore {
  ChatStore._();

  static final Map<String, ValueNotifier<List<ChatMessage>>> _rooms =
      <String, ValueNotifier<List<ChatMessage>>>{};

  /// Daftar pesan untuk GO tertentu. Room baru langsung berisi
  /// pengumuman sistem. Untuk GO milik orang lain ditambah sapaan admin
  /// (data contoh; hapus bagian itu bila sudah memakai backend).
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
        if (!OwnedGoStore.isOwner(group))
          ChatMessage(
            text: 'Halo semua! Selamat datang di ${group.name}. Kalau ada '
                'pertanyaan soal barang atau biaya, tanya di sini ya.',
            sentAt: now,
            isAdmin: true,
            senderName: group.seller,
          ),
      ]);
    });
  }

  /// [asAdmin] true bila pengirim adalah pemilik GO ini.
  static void send(GoGroup group, String text, {bool asAdmin = false}) {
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
  }

  /// Kirim foto (mis. bukti transfer) dengan keterangan opsional.
  static void sendPhoto(
    GoGroup group,
    Uint8List bytes,
    String caption, {
    bool asAdmin = false,
  }) {
    _append(
      group,
      ChatMessage(
        text: caption.trim(),
        sentAt: DateTime.now(),
        isMine: true,
        isAdmin: asAdmin,
        imageBytes: bytes,
      ),
    );
  }

  static void _append(GoGroup group, ChatMessage message) {
    final notifier = room(group);
    notifier.value = [...notifier.value, message];
  }
}
