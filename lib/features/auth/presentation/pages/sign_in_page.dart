import 'package:flutter/material.dart';

import '../../../profile/data/profile_store.dart';
import '../data/auth_service.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_switch_link.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  static const String routeName = '/sign-in';

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan kata sandi wajib diisi.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await AuthService.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      final user = result['user'];
      if (user != null && user['name'] != null) {
        ProfileStore.suggestNameFromEmail(user['name'].toString());
      } else {
        ProfileStore.suggestNameFromEmail(email);
      }

      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      footnote: 'Dengan masuk, kamu menyetujui Syarat & Ketentuan dan '
          'Kebijakan Privasi GOGether.',
      children: [
        AuthTextField(
          label: 'Email',
          hint: 'kamu@email.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),
        AuthTextField(
          label: 'Kata sandi',
          hint: 'Minimal 8 karakter',
          controller: _passwordController,
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: _isLoading ? 'Memproses...' : 'Sign in',
          onPressed: _isLoading ? () {} : _onSignIn,
        ),
        const SizedBox(height: 26),
        AuthSwitchLink(
          prompt: 'Baru di sini?',
          action: 'Sign up',
          onTap: () =>
              Navigator.of(context).pushReplacementNamed('/sign-up'),
        ),
      ],
    );
  }
}