import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../core/payment_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';

class PaymentScreen extends StatefulWidget {
  final Order order;

  const PaymentScreen({super.key, required this.order});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Timer? _timer;
  int _remaining = 15 * 60;
  bool _checking = false;

  Order get order => widget.order;
  bool get _isQris => order.paymentMethod == 'qris';
  bool get _expired => _remaining <= 0;

  String get _clock {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remaining <= 1) {
        t.cancel();
        setState(() => _remaining = 0);
        context.read<OrderProvider>().cancel(order);
        return;
      }
      setState(() => _remaining--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _copy(String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppColors.navy, // SnackBar biru, bukan hitam
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    
    final op = context.read<OrderProvider>();
    final nav = context.read<NavProvider>();
    final navigator = Navigator.of(context);
    
    op.markPaid(order);

    // --- MENCEGAH SNACKBAR HITAM DARI PROVIDER ---
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).clearSnackBars();
    }
    // ----------------------------------------------

    _timer?.cancel();
    setState(() => _checking = false);

    // --- DIALOG SUKSES YANG LEBIH ELEGAN ---
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4), // Latar belakang dialog dibuat lebih soft
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, t, child) => Transform.scale(scale: t, child: child),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9), // Hijau sangat muda
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, size: 48, color: Color(0xFF4CAF50)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Pembayaran Berhasil!',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pesananmu sedang diproses oleh tim KostCare.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13, 
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: PrimaryButton(
                  label: 'Lihat Pesanan',
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    navigator.popUntil((r) => r.isFirst);
    nav.setTab(2);
  }

  Widget _header(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8, top + 8, 8, 70),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, Color(0xFF8DB8F0)],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    size: 20, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  _isQris ? 'Pembayaran QRIS' : 'Virtual Account BCA',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Total Tagihan',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            rupiah(order.data.total),
            style: GoogleFonts.inter(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule, size: 14, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  _expired
                      ? 'Waktu pembayaran habis'
                      : '${_isQris ? 'Berakhir dalam' : 'Batas bayar'} $_clock',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shell(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: child,
      );

  Widget _infoRow() {
    final d = order.data;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Layanan', 
              style: GoogleFonts.inter(
                fontSize: 12, 
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              d.service.name,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Jadwal', 
              style: GoogleFonts.inter(
                fontSize: 12, 
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              jadwalSingkat(d.date, d.timeSlot),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _qrImage() {
    final payload =
        'KOSTCARE|${order.code}|${order.data.total}|${PaymentConfig.merchantName}';
    return Image.asset(
      PaymentConfig.qrisAsset,
      width: 190,
      height: 190,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => QrImageView(
        data: payload,
        version: QrVersions.auto,
        size: 190,
        padding: EdgeInsets.zero,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: AppColors.navy,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: AppColors.navy,
        ),
      ),
    );
  }

  Widget _qrisCard() {
    return _shell(
      Column(
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  PaymentConfig.merchantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.verified, size: 16, color: AppColors.primary),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'QRIS',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: _qrImage(),
          ),
          const SizedBox(height: 16),
          Text(
            'Scan dengan e-wallet atau mobile banking pilihanmu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13, 
              fontWeight: FontWeight.w500,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Masukkan nominal sesuai tagihan: ${rupiah(order.data.total)}',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12, 
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade200, thickness: 1.5),
          const SizedBox(height: 16),
          _infoRow(),
        ],
      ),
    );
  }

  Widget _vaCard() {
    return _shell(
      Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'BCA Virtual Account',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const Icon(Icons.verified_user, size: 22, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 16),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  'Nomor Virtual Account',
                  style: GoogleFonts.inter(
                    fontSize: 12, 
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  order.vaNumber,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _copy(order.vaNumber.replaceAll(' ', ''), 'Nomor VA disalin'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.copy, size: 18, color: AppColors.navy),
                  const SizedBox(width: 8),
                  Text(
                    'Salin Nomor VA',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade200, thickness: 1.5),
          const SizedBox(height: 16),
          _infoRow(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _header(context),
                  Transform.translate(
                    offset: const Offset(0, -46),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _isQris ? _qrisCard() : _vaCard(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: PrimaryButton(
                label: _expired
                    ? 'Pembayaran Kedaluwarsa'
                    : (_checking ? 'Memeriksa...' : 'Cek Status Pembayaran'),
                onPressed: (_expired || _checking) ? () {} : _check,
              ),
            ),
          ),
        ],
      ),
    );
  }
}