import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Buka foto layar penuh (bisa di-zoom / digeser).
Future<void> openPhotoViewer(BuildContext context, Uint8List bytes) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PhotoViewerPage(bytes: bytes)),
  );
}

class PhotoViewerPage extends StatelessWidget {
  const PhotoViewerPage({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
