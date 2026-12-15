import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // IMPORT FONT INTER
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../assistant/assistant_screen.dart';
import '../auth/login_screen.dart';
import 'about_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  ImageProvider? _avatarImage(UserProvider user) {
    if (user.photoBytes != null) return MemoryImage(user.photoBytes!);
    final url = user.photoUrl;
    if (url != null && url.isNotEmpty) return NetworkImage(url);
    return null;
  }

  Future<void> _changePhoto(BuildContext context) async {
    final user = context.read<UserProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final hasPhoto = _avatarImage(user) != null;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD5DAE3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppColors.primary),
                title: Text(
                  'Pilih dari Galeri',
                  style: GoogleFonts.inter(),
                ),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined,
                    color: AppColors.primary),
                title: Text(
                  'Ambil Foto',
                  style: GoogleFonts.inter(),
                ),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              if (hasPhoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: Color(0xFFC0392B)),
                  title: Text(
                    'Hapus Foto',
                    style: GoogleFonts.inter(color: const Color(0xFFC0392B)),
                  ),
                  onTap: () => Navigator.pop(ctx, 'remove'),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null) return;

    if (choice == 'remove') {
      user.removePhoto();
      messenger.showSnackBar(
        SnackBar(content: Text('Foto profil dihapus', style: GoogleFonts.inter())),
      );
      return;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      user.setPhoto(bytes);
      messenger.showSnackBar(
        SnackBar(content: Text('Foto profil diperbarui', style: GoogleFonts.inter())),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text('Foto tidak dapat dipilih. Coba lagi.', style: GoogleFonts.inter())),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Keluar dari akun?',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
        content: Text(
          'Kamu perlu login lagi untuk memesan layanan.',
          style: GoogleFonts.inter(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Keluar',
              style: GoogleFonts.inter(color: const Color(0xFFC0392B)),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    context.read<OrderProvider>().clear();
    context.read<UserProvider>().clearProfile();
    context.read<NavProvider>().setTab(0);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final orders = context.watch<OrderProvider>().orders;
    final image = _avatarImage(user);
    final initial =
        user.name.trim().isEmpty ? '?' : user.name.trim()[0].toUpperCase();
    final top = MediaQuery.of(context).padding.top;

    final total = orders.length;
    final done = orders.where((o) => o.status == OrderStatus.selesai).length;
    final reviews = orders.where((o) => o.isReviewed).length;

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ================= HEADER (nuansa biru lebih elegan) =================
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFBFDCFF), // biru lembut di atas
                  Color(0xFFDDEBFF), // transisi biru muda
                  AppColors.background, // menyatu ke background
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Profile',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 20),
                // ---- Avatar dengan ring gradient biru ----
                GestureDetector(
                  onTap: () => _changePhoto(context),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF8CBBFF), AppColors.primary],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: AppColors.light,
                            backgroundImage: image,
                            child: image == null
                                ? Text(
                                    initial,
                                    style: GoogleFonts.inter(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.camera_alt,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user.name,
                  style: GoogleFonts.inter(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email.isEmpty ? '-' : user.email,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF7C8594),
                  ),
                ),
                const SizedBox(height: 20),
                // ---- Kartu statistik dengan shadow biru lembut ----
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE3EEFF)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _Stat(value: '$total', label: 'Pesanan'),
                      const _StatDivider(),
                      _Stat(value: '$done', label: 'Selesai'),
                      const _StatDivider(),
                      _Stat(value: '$reviews', label: 'Ulasan'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // ================= MENU (tidak diubah, hanya Alamat dihapus) =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('Akun'),
                _MenuGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.edit_outlined,
                      title: 'Edit Profil',
                      subtitle: 'Ubah nama dan email',
                      onTap: () => _open(context, const EditProfileScreen()),
                    ),
                    // ❌ Menu "Alamat Kos" DIHAPUS sesuai permintaan
                    _MenuTile(
                      icon: Icons.lock_outline,
                      title: 'Ubah Password',
                      subtitle: 'Jaga keamanan akunmu',
                      onTap: () =>
                          _open(context, const ChangePasswordScreen()),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const _SectionTitle('Bantuan'),
                _MenuGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.headset_mic_outlined,
                      title: 'Customer Service',
                      subtitle: 'Tanya KostCare Assistant',
                      onTap: () => _open(context, const AssistantScreen()),
                    ),
                    _MenuTile(
                      icon: Icons.info_outline,
                      title: 'Tentang KostCare',
                      subtitle: 'Versi 1.0.0',
                      onTap: () => _open(context, const AboutScreen()),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => _logout(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE0E0),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout,
                            size: 18, color: Color(0xFFC0392B)),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFC0392B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFF7C8594),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: const Color(0xFFE3E9F4));
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 0, 10),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final List<Widget> children;

  const _MenuGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(const Divider(height: 1, indent: 64));
      items.add(children[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6ECF7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: items),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE6F2FF), Color(0xFFC9E1FA)],
                ),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF7C8594),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA7ADBA)),
          ],
        ),
      ),
    );
  }
}