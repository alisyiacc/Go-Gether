import 'dart:typed_data';

/// Satu pesan di room chat GO: teks, foto, atau pengumuman sistem.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.sentAt,
    this.isMine = false,
    this.isSystem = false,
    this.isAdmin = false,
    this.senderName,
    this.imageBytes,
  });

  /// Isi pesan. Untuk pesan foto, ini adalah keterangan (boleh kosong).
  final String text;
  final DateTime sentAt;

  /// Pesan yang dikirim user sendiri (tampil di kanan).
  final bool isMine;

  /// Pengumuman otomatis dari GOGether (tampil di tengah).
  final bool isSystem;

  /// Pengirim adalah admin (pemilik / seller) grup ini.
  final bool isAdmin;

  /// Nama pengirim yang ditampilkan di atas bubble (opsional).
  final String? senderName;

  /// Isi foto bila ini pesan foto (mis. bukti transfer).
  final Uint8List? imageBytes;

  bool get hasImage => imageBytes != null;
}
