import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/dark_button.dart';
import '../../../../shared/widgets/icon_square_button.dart';

/// Pratinjau foto sebelum dikirim ke chat. Mengembalikan keterangan
/// (bisa kosong) bila user menekan kirim, atau null bila dibatalkan.
Future<String?> showPhotoSendSheet(BuildContext context, Uint8List bytes) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    constraints: const BoxConstraints(maxWidth: 520),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.ink, width: 1.2),
    ),
    builder: (_) => _PhotoSendSheet(bytes: bytes),
  );
}

class _PhotoSendSheet extends StatefulWidget {
  const _PhotoSendSheet({required this.bytes});

  final Uint8List bytes;

  @override
  State<_PhotoSendSheet> createState() => _PhotoSendSheetState();
}

class _PhotoSendSheetState extends State<_PhotoSendSheet> {
  final TextEditingController _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Kirim foto',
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
                  tooltip: 'Batal',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 240,
                color: AppColors.lavenderSoft,
                child: Image.memory(
                  widget.bytes,
                  fit: BoxFit.contain,
                  cacheWidth: 900,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lavenderSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.lock_outline_rounded,
                        size: 16, color: AppColors.ink),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mengirim bukti transfer? Tutupi nomor rekening dan '
                      'data sensitif lain sebelum mengirim.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                        color: AppColors.body,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _caption,
              minLines: 1,
              maxLines: 3,
              cursorColor: AppColors.ink,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
              decoration: InputDecoration(
                hintText: 'Tambahkan keterangan (opsional)',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.hint,
                ),
                filled: true,
                fillColor: AppColors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.inputBorder,
                    width: 1.2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppColors.ink, width: 1.2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DarkButton(
              label: 'Kirim foto',
              showArrow: false,
              onPressed: () => Navigator.of(context).pop(_caption.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
