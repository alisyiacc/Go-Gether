import 'package:flutter/material.dart';

/// Lebar desain (dalam dp) yang dipakai sebagai acuan tampilan GOGether.
/// Semua ukuran di desain dihitung pada lebar ini, lalu diskalakan
/// proporsional ke lebar layar HP yang sebenarnya.
///
/// Contoh HP Android 1080 x 2340 px:
///   - 420 dpi (DPR 2.625) -> lebar ~411 dp, skala ~1.05
///   - 480 dpi (DPR 3.0)   -> lebar  360 dp, skala ~0.92
/// Di keduanya tampilan tetap sama persis proporsinya.
const double kDesignWidth = 390;

/// Layar yang lebih lebar dari ini (tablet / Chrome desktop) tidak
/// diskalakan; tampilannya tetap seperti sebelumnya.
const double kMaxScaledWidth = 600;

/// Membungkus seluruh aplikasi: tata letak dibuat pada lebar [kDesignWidth],
/// lalu diperbesar / diperkecil seragam sesuai lebar layar.
/// Dipasang lewat `MaterialApp.builder` di main.dart.
class DesignScaler extends StatelessWidget {
  const DesignScaler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;

    if (width <= 0 || width > kMaxScaledWidth) return child;

    final scale = width / kDesignWidth;
    final designHeight = mq.size.height / scale;

    // Pengaturan ukuran font sistem tetap dihormati, tapi dibatasi supaya
    // desain tidak pecah (0.9x - 1.1x).
    final systemTextScale = (mq.textScaler.scale(100) / 100).clamp(0.9, 1.1);

    final scaled = mq.copyWith(
      size: Size(kDesignWidth, designHeight),
      devicePixelRatio: mq.devicePixelRatio * scale,
      padding: mq.padding / scale,
      viewPadding: mq.viewPadding / scale,
      viewInsets: mq.viewInsets / scale,
      systemGestureInsets: mq.systemGestureInsets / scale,
      textScaler: TextScaler.linear(systemTextScale.toDouble()),
    );

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: kDesignWidth,
          height: designHeight,
          child: MediaQuery(data: scaled, child: child),
        ),
      ),
    );
  }
}
