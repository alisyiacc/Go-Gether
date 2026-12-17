import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/icon_square_button.dart';
import '../../../community/data/joined_go_store.dart';
import '../../../community/data/owned_go_store.dart';
import '../../../community/presentation/pages/chat_room_page.dart';
import '../../domain/go_group.dart';
import 'go_avatar.dart';
import 'neon_art.dart';

/// Bottom sheet "Kenalan dulu sama GO-nya."
Future<void> showGoDetailSheet(
  BuildContext context,
  GoGroup group, {
  bool fromChat = false,
}) {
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
    builder: (_) => _GoDetailSheet(group: group, fromChat: fromChat),
  );
}

class _GoDetailSheet extends StatefulWidget {
  const _GoDetailSheet({required this.group, this.fromChat = false});

  final GoGroup group;
  final bool fromChat;

  @override
  State<_GoDetailSheet> createState() => _GoDetailSheetState();
}

class _GoDetailSheetState extends State<_GoDetailSheet> {
  late bool _joined = JoinedGoStore.isJoined(widget.group) ||
      OwnedGoStore.isOwner(widget.group);
  bool _justJoined = false;
  bool _isJoining = false;
  late int _memberCount = widget.group.members;

  GoGroup get _updatedGroup => GoGroup(
        id: widget.group.id,
        rank: widget.group.rank,
        initials: widget.group.initials,
        avatarColor: widget.group.avatarColor,
        name: widget.group.name,
        category: widget.group.category,
        country: widget.group.country,
        members: _memberCount,
        rating: widget.group.rating,
        reviews: widget.group.reviews,
        seller: widget.group.seller,
        image: widget.group.image,
        customDescription: widget.group.customDescription,
      );

  Future<void> _join() async {
    if (_isJoining) return;
    setState(() => _isJoining = true);

    try {
      if (widget.group.id != null) {
        final res =
            await ApiClient.dio.post('/go-groups/${widget.group.id}/join');
        final data = res.data;
        if (data is Map) {
          final serverCount = data['members_count'] ??
              (data['group'] is Map ? data['group']['members_count'] : null);
          if (serverCount != null) {
            _memberCount = int.tryParse('$serverCount') ?? (_memberCount + 1);
          } else {
            _memberCount += 1;
          }
        }
      } else {
        _memberCount += 1;
      }
    } catch (_) {
      _memberCount += 1;
    }

    JoinedGoStore.join(_updatedGroup);
    if (!mounted) return;
    setState(() {
      _isJoining = false;
      _joined = true;
      _justJoined = true;
    });
  }

  void _openChat() {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => ChatRoomPage(group: _updatedGroup),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _justJoined
                      ? 'Berhasil bergabung'
                      : 'Kenalan dulu sama GO-nya.',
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
          const SizedBox(height: 18),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, if (current != null) current],
              ),
              child: _justJoined
                  ? _buildSuccess(key: const ValueKey('success'))
                  : _buildDetail(key: const ValueKey('detail')),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- tampilan sukses gabung ----------
  Widget _buildSuccess({Key? key}) {
    final group = _updatedGroup;
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: AppColors.lime,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, size: 30, color: AppColors.ink),
        ),
        const SizedBox(height: 16),
        Text(
          'Kamu sudah bergabung!',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selamat datang di ${group.name}. Masuk ke room chat untuk '
          'menyapa seller dan anggota lain.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: AppColors.body,
          ),
        ),
        const SizedBox(height: 20),
        _PrimaryAction(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Lihat room chat',
          onTap: _openChat,
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Nanti saja',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- tampilan detail GO ----------
  Widget _buildDetail({Key? key}) {
    final group = _updatedGroup;
    final showChatButton = _joined && !widget.fromChat;

    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GoAvatar(
              initials: group.initials,
              color: group.avatarColor,
              goName: group.name,
              size: 54,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        'oleh ${group.seller}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.verified_outlined,
                          size: 15, color: AppColors.purple),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 132,
            width: double.infinity,
            child: group.image != null
                ? Image(image: group.image!, fit: BoxFit.cover)
                : const BokehArt(),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.lavenderSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.category,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${group.country} · $_memberCount anggota',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: AppColors.star),
                  const SizedBox(width: 4),
                  Text(
                    '${group.rating} / 5 · ${group.reviews} ulasan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          group.description,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: AppColors.body,
          ),
        ),
        const SizedBox(height: 18),
        if (!_joined) ...[
          _PrimaryAction(
            icon: Icons.people_outline,
            label: _isJoining ? 'Bergabung...' : 'Ya, gabung GO ini',
            onTap: _join,
          ),
          const SizedBox(height: 6),
        ] else if (showChatButton) ...[
          _PrimaryAction(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Lihat room chat',
            onTap: _openChat,
          ),
          const SizedBox(height: 6),
        ],
        if (_joined && !OwnedGoStore.isOwner(widget.group)) ...[
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () async {
                final nav = Navigator.of(context);
                await JoinedGoStore.leave(widget.group);
                nav.pop();
                if (widget.fromChat) {
                  nav.maybePop();
                }
              },
              child: Text(
                'Keluar dari GO',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFB3412F),
                ),
              ),
            ),
          ),
        ],
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              _joined ? 'Tutup' : 'Lihat-lihat dulu',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: AppColors.ink),
                const SizedBox(width: 8),
                Text(
                  label,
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
    );
  }
}