import 'package:flutter/material.dart';
import 'package:kostcare/widgets/app_text_field.dart';
import 'package:kostcare/widgets/google_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 48),
            // Logo
            Image.asset(
              'assets/images/logo.png',
              width: 64,
              height: 64,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.home,
                size: 64,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            // Title
            const Text(
              'Halo, Selamat Datang!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF185098),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Masuk ke akun KostCare Anda',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Email field
            const Text(
              'Email',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _emailController,
              hint: 'Alamat email',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!value.contains('@')) {
                  return 'Email harus mengandung @';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Password field
            const Text(
              'Password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _passwordController,
              hint: 'Kata sandi',
              icon: Icons.lock,
              isPassword: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (value.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            // Login button
            ElevatedButton(
              onPressed: () {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login berhasil (sementara)')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF185098),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: const Text('Masuk'),
            ),
            const SizedBox(height: 12),
            // "Belum punya akun? Daftar"
            TextButton(
              onPressed: () {
                if (context.mounted) {
                  Navigator.pushNamed(context, '/register');
                }
              },
              child: const Text('Belum punya akun? Daftar'),
            ),
            const SizedBox(height: 16),
            // "atau"
            const Text(
              'atau',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // Login dengan Google
            const GoogleButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}