import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';
import '../shell/main_shell.dart';
import 'register_screen.dart';
import '../../widgets/auth_parts.dart';
import '../../services/api_service.dart';
import 'forgot_password_screen.dart';   // ← TAMBAHAN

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

  void _login() {
    if (_formKey.currentState!.validate()) {
      _loginWithBackend();
    }
  }

  Future<void> _loginWithBackend() async {
    final email = _emailC.text.trim();
    final password = _passC.text;

    try {
      final data = await ApiService.login(email: email, password: password);
      if (!mounted) return;
      // Simpan token ke ApiService
      ApiService.setToken(data['token'] ?? '');
      // Update user provider - extract email and name from user Map
      context.read<UserProvider>().login(
        data['user']['email'] ?? email,
        nameFromBackend: data['user']['name']?.toString(),
      );
      // Fetch orders dari backend setelah login berhasil
      final orderProvider = context.read<OrderProvider>();
      orderProvider.fetchOrders();
      // Navigasi ke home
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (e) {
      // Tampilkan error dan tetap di halaman login
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login gagal: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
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
        // ── TAMBAHAN: link Lupa Password? ──
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ForgotPasswordScreen(),
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Lupa Password?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2F7BE0),
              ),
            ),
          ),
        ),
        // ── AKHIR TAMBAHAN ──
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
          onPressed: () {
            // Login with Google - simpan email lokal, token akan di-set saat login backend
            context.read<UserProvider>().loginWithGoogle(
              name: 'Pengguna',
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