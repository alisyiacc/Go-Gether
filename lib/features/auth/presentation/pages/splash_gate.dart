import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../shell/presentation/main_shell.dart';
import '../data/auth_service.dart';
import 'sign_in_page.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  static const routeName = '/';

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      _go(SignInPage.routeName);
      return;
    }

    // Pulihkan token ke memori, lalu cek ke server apakah masih valid.
    await ApiClient.setToken(token);
    try {
      final res = await ApiClient.dio.get('/me');
      AuthService.applyPayloadFromServer(res.data);
      _go(MainShell.routeName);
    } catch (_) {
      // Token kedaluwarsa / ditolak server -> bersihkan, balik ke login.
      await ApiClient.setToken(null);
      _go(SignInPage.routeName);
    }
  }

  void _go(String route) {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}