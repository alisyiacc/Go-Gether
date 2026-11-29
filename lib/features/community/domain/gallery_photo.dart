import 'dart:typed_data';

/// Foto dagangan di galeri sebuah GO.
class GalleryPhoto {
  const GalleryPhoto({
    required this.bytes,
    required this.name,
    required this.addedAt,
  });

  final Uint8List bytes;
  final String name;
  final DateTime addedAt;
}
