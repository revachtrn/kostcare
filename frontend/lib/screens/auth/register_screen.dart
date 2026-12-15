import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';
import '../shell/main_shell.dart';
import '../../widgets/auth_parts.dart';
import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  Future<void> _registerWithBackend() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameC.text.trim();
    final email = _emailC.text.trim();
    final password = _passC.text;

    try {
      final data = await ApiService.register(
        name: name,
        email: email,
        password: password,
      );
      if (!mounted) return;
      // Simpan token ke ApiService
      ApiService.setToken(data['token'] ?? '');
      // Update user provider
      context.read<UserProvider>().register(name, email);
      // Navigasi ke home
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (e) {
      // Tampilkan error dan tetap di halaman register
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Daftar gagal: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _register() {
    _registerWithBackend();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      formKey: _formKey,
      title: 'Buat Akun',
      subtitle: 'Mulai pengalaman kost yang lebih\nnyaman bersama KostCare.',
      children: [
        AppTextField(
          hint: 'Nama Lengkap',
          icon: Icons.person_outline,
          controller: _nameC,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
        ),
        const SizedBox(height: 10),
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
        const SizedBox(height: 10),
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
        const SizedBox(height: 10),
        AppTextField(
          hint: 'Konfirmasi Password',
          icon: Icons.lock_outline,
          isPassword: true,
          controller: _confirmC,
          validator: (v) => v != _passC.text ? 'Password tidak sama' : null,
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: 'Daftar', onPressed: _register),
        const SizedBox(height: 14),
        AuthSwitchText(
          question: 'Sudah punya akun?',
          action: 'Login',
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(height: 14),
        const OrDivider(),
        const SizedBox(height: 16),
        GoogleButton(
          label: 'Daftar dengan Google',
          onPressed: () {
            // Login with Google - simpan email lokal, token akan di-set saat login backend
            context.read<UserProvider>().loginWithGoogle(
              name: 'Pengguna Google',
              email: 'pengguna@gmail.com',
            );
            context.read<NavProvider>().setTab(0);
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainShell()),
              (route) => false,
            );
          },
        ),
      ],
    );
  }
}