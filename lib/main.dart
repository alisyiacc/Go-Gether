import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/responsive/design_scaler.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/auth/presentation/pages/splash_gate.dart';
import 'features/shell/presentation/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Aplikasi HP: hanya tampil tegak (portrait).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Status bar transparan dengan ikon gelap, navigation bar selaras
  // dengan warna latar krem aplikasi.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GOGether',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        final scaledChild = DesignScaler(child: child ?? const SizedBox.shrink());

        final screenSize = MediaQuery.of(context).size;
        if (kIsWeb || screenSize.width > 500) {
          const double mobileWidth = 412.0;
          const double mobileHeight = 732.0;

          return ColoredBox(
            color: Colors.black,
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: mobileWidth,
                  height: mobileHeight,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: const Size(mobileWidth, mobileHeight),
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                    ),
                    child: scaledChild,
                  ),
                ),
              ),
            ),
          );
        }

        return scaledChild;
      },
      initialRoute: SplashGate.routeName,
      routes: {
        SplashGate.routeName: (_) => const SplashGate(),
        SignInPage.routeName: (_) => const SignInPage(),
        SignUpPage.routeName: (_) => const SignUpPage(),
        MainShell.routeName: (_) => const MainShell(),
      },
    );
  }
}