import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/auth_parts.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';
import '../shell/main_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  void _enter(String email) {
    // Sementara: belum terhubung ke backend.
    context.read<UserProvider>().login(email);
    context.read<NavProvider>().setTab(0);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      _enter(_emailC.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      formKey: _formKey,
      title: 'Halo, Selamat Datang!',
      subtitle: 'Masuk untuk melanjutkan pengalaman\nterbaik bersama KostCare.',
      children: [
        AppTextField(
          hint: 'Email',
          icon: Icons.mail_outline,
          controller: _emailC,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
            if (!v.contains('@')) return 'Format email tidak valid';
            return null;
          },
        ),
        const SizedBox(height: 15),
        AppTextField(
          hint: 'Password',
          icon: Icons.lock_outline,
          isPassword: true,
          controller: _passC,
          validator: (v) {
            if (v == null || v.isEmpty) return 'Password wajib diisi';
            if (v.length < 6) return 'Minimal 6 karakter';
            return null;
          },
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Login', onPressed: _login),
        const SizedBox(height: 14),
        AuthSwitchText(
          question: 'Belum punya akun?',
          action: 'Daftar',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
        ),
        const SizedBox(height: 14),
        const OrDivider(),
        const SizedBox(height: 16),
        GoogleButton(
          label: 'Login dengan Google',
          onPressed: () => _enter('pengguna@gmail.com'),
        ),
      ],
    );
  }
}