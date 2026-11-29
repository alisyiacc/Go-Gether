import 'package:flutter/foundation.dart';

import '../../home/domain/go_group.dart';
import '../domain/gallery_photo.dart';

/// Penyimpanan sementara (in-memory) galeri foto dagangan tiap GO.
class GalleryStore {
  GalleryStore._();

  static final Map<String, ValueNotifier<List<GalleryPhoto>>> _galleries =
      <String, ValueNotifier<List<GalleryPhoto>>>{};

  static ValueNotifier<List<GalleryPhoto>> photos(GoGroup group) {
    return _galleries.putIfAbsent(
      group.name,
      () => ValueNotifier<List<GalleryPhoto>>(<GalleryPhoto>[]),
    );
  }

  /// Tambah foto baru; yang terbaru tampil paling awal.
  static void add(GoGroup group, List<GalleryPhoto> newPhotos) {
    final notifier = photos(group);
    notifier.value = [...newPhotos.reversed, ...notifier.value];
  }
}
