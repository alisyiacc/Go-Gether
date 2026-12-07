import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../home/domain/go_group.dart';
import '../../../home/presentation/widgets/go_avatar.dart';
import '../../../home/presentation/widgets/go_detail_sheet.dart';
import '../../data/chat_store.dart';
import '../../data/gallery_store.dart';
import '../../data/joined_go_store.dart';
import '../../data/owned_go_store.dart';
import '../../domain/chat_message.dart';
import '../../domain/gallery_photo.dart';
import '../widgets/community_tabs.dart';
import '../widgets/go_avatar_sheet.dart';
import '../widgets/photo_send_sheet.dart';
import 'photo_viewer_page.dart';

/// Room chat sebuah GO: tab Chat (teks + foto) dan tab Galeri dagangan.
class ChatRoomPage extends StatefulWidget {
  const ChatRoomPage({super.key, required this.group});

  final GoGroup group;

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final ImagePicker _picker = ImagePicker();

  int _tab = 0; // 0 = Chat, 1 = Galeri

  /// true bila user adalah pemilik (admin) GO ini.
  bool get _isOwner => OwnedGoStore.isOwner(widget.group);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom(animate: false));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------- aksi ----------

  void _scrollToBottom({bool animate = true}) {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    if (animate) {
      _scroll.animateTo(
        max,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    } else {
      _scroll.jumpTo(max);
    }
  }

  void _afterSend() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    ChatStore.send(widget.group, _controller.text, asAdmin: _isOwner);
    _controller.clear();
    _focus.requestFocus();
    _afterSend();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Pilih foto dari galeri HP lalu kirim ke chat (mis. bukti transfer).
  Future<void> _pickAndSendPhoto() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final caption = await showPhotoSendSheet(context, bytes);
      if (caption == null || !mounted) return;
      ChatStore.sendPhoto(widget.group, bytes, caption, asAdmin: _isOwner);
      _afterSend();
    } catch (_) {
      _showError('Tidak bisa membuka galeri. Coba lagi.');
    }
  }

  /// Seller menambahkan foto dagangan ke galeri GO.
  Future<void> _addGalleryPhotos() async {
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (files.isEmpty) return;
      final photos = <GalleryPhoto>[];
      for (final f in files) {
        photos.add(
          GalleryPhoto(
            bytes: await f.readAsBytes(),
            name: f.name,
            addedAt: DateTime.now(),
          ),
        );
      }
      if (!mounted) return;
      GalleryStore.add(widget.group, photos);
    } catch (_) {
      _showError('Tidak bisa membuka galeri. Coba lagi.');
    }
  }

  Future<void> _confirmLeave() async {
    final group = widget.group;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.ink, width: 1.2),
        ),
        title: Text(
          'Keluar dari ${group.name}?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        content: Text(
          'GO ini akan hilang dari daftar Joined GO. Kamu bisa bergabung '
          'lagi kapan saja.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: AppColors.body,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Keluar',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: const Color(0xFFB3412F),
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    JoinedGoStore.leave(group);
    nav.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Kamu keluar dari ${group.name}.')),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final group = widget.group;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                _buildHeader(group),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: ValueListenableBuilder<List<GalleryPhoto>>(
                    valueListenable: GalleryStore.photos(group),
                    builder: (context, photos, _) {
                      return CommunityTabs(
                        labels: ['Chat', 'Galeri (${photos.length})'],
                        index: _tab,
                        onChanged: (i) {
                          setState(() => _tab = i);
                          if (i == 0) {
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => _scrollToBottom(animate: false),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1.2,
                  color: AppColors.divider,
                ),
                Expanded(
                  child: _tab == 0 ? _buildChat(group) : _buildGallery(group),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(GoGroup group) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          _SquareIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
          // Ketuk nama / avatar untuk melihat info GO.
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showGoDetailSheet(context, group, fromChat: true),
              child: Row(
                children: [
                  GoAvatar(
                    initials: group.initials,
                    color: group.avatarColor, goName: group.name,
                    size: 42,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          '${group.members} anggota · ${group.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Pojok kanan atas: admin bisa ubah foto GO, anggota bisa keluar.
          if (_isOwner) ...[
            const SizedBox(width: 10),
            _SquareIconButton(
              icon: Icons.photo_camera_outlined,
              tooltip: 'Ubah foto GO',
              onTap: () => showGoAvatarSheet(context, group),
            ),
          ] else ...[
            const SizedBox(width: 10),
            _SquareIconButton(
              icon: Icons.logout_rounded,
              tooltip: 'Keluar dari GO',
              color: const Color(0xFFB3412F),
              borderColor: const Color(0xFFE8C3BB),
              onTap: _confirmLeave,
            ),
          ],
        ],
      ),
    );
  }

  // ----- tab Chat -----
  Widget _buildChat(GoGroup group) {
    return Column(
      children: [
        Expanded(
          child: ValueListenableBuilder<List<ChatMessage>>(
            valueListenable: ChatStore.room(group),
            builder: (context, messages, _) {
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                itemCount: messages.length,
                itemBuilder: (context, i) =>
                    _MessageItem(message: messages[i]),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 1.2),
            ),
          ),
          child: Row(
            children: [
              Tooltip(
                message: 'Kirim foto',
                child: Material(
                  color: AppColors.white,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.inputBorder, width: 1.2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _pickAndSendPhoto,
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.image_outlined,
                          size: 22, color: AppColors.ink),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  onSubmitted: (_) => _send(),
                  textInputAction: TextInputAction.send,
                  cursorColor: AppColors.ink,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan...',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.hint,
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: const BorderSide(
                        color: AppColors.inputBorder,
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide:
                          const BorderSide(color: AppColors.ink, width: 1.2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'Kirim',
                child: Material(
                  color: AppColors.lime,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.ink, width: 1.2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _send,
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.send_rounded,
                          size: 20, color: AppColors.ink),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----- tab Galeri -----
  Widget _buildGallery(GoGroup group) {
    return ValueListenableBuilder<List<GoGroup>>(
      valueListenable: OwnedGoStore.owned,
      builder: (context, _, __) {
        // Hanya pemilik (admin) GO ini yang boleh menambah foto dagangan.
        final isSeller = OwnedGoStore.isOwner(group);
        return ValueListenableBuilder<List<GalleryPhoto>>(
          valueListenable: GalleryStore.photos(group),
          builder: (context, photos, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Foto dagangan dari seller',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (isSeller)
                        Material(
                          color: AppColors.lime,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _addGalleryPhotos,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_photo_alternate_outlined,
                                      size: 17, color: AppColors.ink),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Tambah foto',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: photos.isEmpty
                      ? _GalleryEmpty(isSeller: isSeller)
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                          itemCount: photos.length,
                          itemBuilder: (context, i) {
                            final photo = photos[i];
                            return GestureDetector(
                              onTap: () =>
                                  openPhotoViewer(context, photo.bytes),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.inputBorder,
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Image.memory(
                                    photo.bytes,
                                    fit: BoxFit.cover,
                                    cacheWidth: 400,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _GalleryEmpty extends StatelessWidget {
  const _GalleryEmpty({required this.isSeller});

  final bool isSeller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_library_outlined,
                size: 40, color: AppColors.hint),
            const SizedBox(height: 12),
            Text(
              'Belum ada foto dagangan.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSeller
                  ? 'Tambahkan foto dagangan supaya anggota bisa melihatnya.'
                  : 'Seller akan membagikan foto dagangan di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: AppColors.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol ikon kotak dengan warna ikon / border yang bisa diatur.
class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.ink,
    this.borderColor = AppColors.inputBorder,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: color),
          ),
        ),
      ),
    );
  }
}

/// Lencana "ADMIN" untuk pesan dari pemilik / seller grup.
class _AdminBadge extends StatelessWidget {
  const _AdminBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'ADMIN',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: AppColors.lime,
        ),
      ),
    );
  }
}

class _MessageItem extends StatelessWidget {
  const _MessageItem({required this.message});

  final ChatMessage message;

  String get _time =>
      '${message.sentAt.hour.toString().padLeft(2, '0')}:'
      '${message.sentAt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.lavenderSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AppColors.body,
              ),
            ),
          ),
        ),
      );
    }

    final mine = message.isMine;
    final maxWidth = math.min(320.0, MediaQuery.sizeOf(context).width * 0.75);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            decoration: BoxDecoration(
              color: mine ? AppColors.lime : AppColors.white,
              border: Border.all(
                color: mine ? AppColors.ink : AppColors.inputBorder,
                width: 1.2,
              ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(mine ? 16 : 4),
                bottomRight: Radius.circular(mine ? 4 : 16),
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (message.senderName != null || message.isAdmin)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.senderName ?? 'Kamu',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        if (message.isAdmin) ...[
                          const SizedBox(width: 6),
                          const _AdminBadge(),
                        ],
                      ],
                    ),
                  ),
                if (message.hasImage)
                  GestureDetector(
                    onTap: () => openPhotoViewer(context, message.imageBytes!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: maxWidth - 20,
                        height: 190,
                        child: Image.memory(
                          message.imageBytes!,
                          fit: BoxFit.cover,
                          cacheWidth: 700,
                        ),
                      ),
                    ),
                  ),
                if (message.text.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      4,
                      message.hasImage ? 8 : 0,
                      4,
                      0,
                    ),
                    child: Text(
                      message.text,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Text(
                    _time,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: mine
                          ? AppColors.ink.withValues(alpha: 0.6)
                          : AppColors.muted,
                    ),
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
