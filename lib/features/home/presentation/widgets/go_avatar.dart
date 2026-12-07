import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../community/data/go_avatar_store.dart';

/// Avatar kotak membulat GO. Menampilkan foto profil GO bila admin sudah
/// mengaturnya (lewat [goName]), kalau belum tampil inisial.
class GoAvatar extends StatelessWidget {
  const GoAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.size = 46,
    this.goName,
  });

  final String initials;
  final Color color;
  final double size;

  /// Nama GO, dipakai untuk mencari foto profilnya.
  final String? goName;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, Uint8List>>(
      valueListenable: GoAvatarStore.photos,
      builder: (context, photos, _) {
        final bytes = goName == null ? null : photos[goName];
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(color: AppColors.ink, width: 1.5),
          ),
          child: bytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(size * 0.28 - 1.5),
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    cacheWidth: (size * 3).round(),
                  ),
                )
              : Text(
                  initials,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: size * 0.3,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
        );
      },
    );
  }
}
