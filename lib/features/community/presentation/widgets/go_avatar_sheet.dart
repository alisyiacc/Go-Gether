import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/icon_square_button.dart';
import '../../../home/domain/go_group.dart';
import '../../../home/presentation/widgets/go_avatar.dart';
import '../../data/go_avatar_store.dart';

/// Pop-up admin untuk mengganti / menghapus foto profil GO.
Future<void> showGoAvatarSheet(BuildContext context, GoGroup group) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    constraints: const BoxConstraints(maxWidth: 520),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.ink, width: 1.2),
    ),
    builder: (_) => _GoAvatarSheet(group: group),
  );
}

class _GoAvatarSheet extends StatefulWidget {
  const _GoAvatarSheet({required this.group});

  final GoGroup group;

  @override
  State<_GoAvatarSheet> createState() => _GoAvatarSheetState();
}

class _GoAvatarSheetState extends State<_GoAvatarSheet> {
  String? _error;

  Future<void> _pick() async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      GoAvatarStore.set(widget.group.name, bytes);
      setState(() => _error = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Tidak bisa membuka galeri. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      child: ValueListenableBuilder(
        valueListenable: GoAvatarStore.photos,
        builder: (context, photos, _) {
          final hasPhoto = photos.containsKey(group.name);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Foto profil GO',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconSquareButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Tutup',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: GoAvatar(
                  initials: group.initials,
                  color: group.avatarColor,
                  goName: group.name,
                  size: 104,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  group.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Foto ini tampil sebagai profil GO-mu di daftar GO dan room '
                'chat.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.body,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.alert,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _pick,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.photo_library_outlined,
                              size: 18, color: AppColors.ink),
                          const SizedBox(width: 8),
                          Text(
                            hasPhoto ? 'Ganti foto' : 'Pilih foto dari galeri',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (hasPhoto) ...[
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => GoAvatarStore.remove(group.name),
                    child: Text(
                      'Hapus foto',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFB3412F),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
