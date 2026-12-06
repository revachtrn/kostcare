import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/auth_parts.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';
import '../shell/main_shell.dart';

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

  void _enter(String name, String email) {
    // Sementara: belum terhubung ke backend.
    context.read<UserProvider>().register(name, email);
    context.read<NavProvider>().setTab(0);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      _enter(_nameC.text, _emailC.text.trim());
    }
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
          onPressed: () => _enter('Pengguna Google', 'pengguna@gmail.com'),
        ),
      ],
    );
  }
}