import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/ui_parts.dart';
import '../payment/payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final BookingData data;

  const CheckoutScreen({super.key, required this.data});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _method = 'qris';
  Order? _order;

  void _pay() {
    final op = context.read<OrderProvider>();
    final order = _order ??= op.create(widget.data, _method);
    order.paymentMethod = _method;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(order: order)),
    );
  }

  BoxDecoration get _cardDeco => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Checkout'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _cardDeco,
                      child: Row(
                        children: [
                          AssetPhoto(
                            path: d.service.image,
                            width: 70,
                            height: 70,
                            radius: BorderRadius.circular(14),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.service.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary, // Warna biru
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${tanggalLengkap(d.date)} • ${d.timeSlot}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.light,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Petugas: ${d.petugasPref}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  rupiah(d.service.price),
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navy, // Warna biru tua
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: _cardDeco,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan Harga',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy, // <--- WARNA DIUBAH JADI BIRU TUA
                            ),
                          ),
                          const SizedBox(height: 14),
                          
                          _PriceRow(d.service.name, rupiah(d.service.price)),
                          
                          if (d.addons.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'No Add-on',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                            
                          for (final a in d.addons)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: _PriceRow(a.name, rupiah(a.price)),
                            ),
                            
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Divider(color: Colors.grey.shade200, thickness: 1),
                          ),
                          
                          _PriceRow(
                            'Total Pembayaran',
                            rupiah(d.total),
                            isTotal: true,
                          ),
                          
                          const SizedBox(height: 24),
                          
                          Text(
                            'Metode Pembayaran',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy, // <--- WARNA DIUBAH JADI BIRU TUA
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          _MethodTile(
                            selected: _method == 'qris',
                            logo: 'assets/images/logo_qris.jpg',
                            title: 'QRIS',
                            subtitle: 'Scan dengan e-wallet atau m-banking',
                            onTap: () => setState(() => _method = 'qris'),
                          ),
                          const SizedBox(height: 12),
                          
                          _MethodTile(
                            selected: _method == 'va',
                            logo: 'assets/images/logo_bca.jpg',
                            title: 'VA BCA',
                            subtitle: 'Bayar melalui Virtual Account BCA',
                            onTap: () => setState(() => _method = 'va'),
                          ),
                        ],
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05), 
                    blurRadius: 10, 
                    offset: const Offset(0, -5)
                  ),
                ],
              ),
              child: SafeArea(
                child: PrimaryButton(label: 'Bayar Sekarang', onPressed: _pay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _PriceRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.inter(
      fontSize: isTotal ? 15 : 13,
      fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
      color: isTotal ? AppColors.navy : Colors.grey.shade700,
    );
    
    final valueStyle = GoogleFonts.inter(
      fontSize: isTotal ? 16 : 13,
      fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
      color: isTotal ? AppColors.primary : AppColors.navy,
    );

    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _MethodTile extends StatelessWidget {
  final bool selected;
  final String logo;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MethodTile({
    required this.selected,
    required this.logo,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.light.withValues(alpha: 0.4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1), 
              blurRadius: 8, 
              offset: const Offset(0, 4)
            )
          ] : [],
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            
            SizedBox(
              width: 44,
              height: 28,
              child: Image.asset(
                logo,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.payments_outlined,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}