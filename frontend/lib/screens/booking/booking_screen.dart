import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../models/models.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/screen_header.dart';
import '../checkout/checkout_screen.dart';
import 'map_picker_screen.dart'; 

class BookingScreen extends StatefulWidget {
  final Service service;
  final List<Addon> addons;

  const BookingScreen({super.key, required this.service, required this.addons});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _slots = [
    '08.00 - 10.00', '09.00 - 11.00', '11.00 - 13.00', '13.00 - 15.00', '15.00 - 17.00',
  ];
  static const _petugas = ['Perempuan', 'Laki-laki', 'Bebas'];
  static const _petugasIcons = [Icons.female, Icons.male, Icons.people_outline];

  final _formKey = GlobalKey<FormState>();
  final _addressC = TextEditingController();
  final _notesC = TextEditingController();
  late DateTime _date;
  String _slot = _slots[1];
  String _pref = _petugas[0];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _addressC.dispose();
    _notesC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          data: BookingData(
            service: widget.service,
            addons: widget.addons,
            date: _date,
            timeSlot: _slot,
            petugasPref: _pref,
            address: _addressC.text.trim(),
            notes: _notesC.text.trim(),
          ),
        ),
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS tidak aktif.')));
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    try {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mengambil lokasi...')));
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          _addressC.text = "${place.street}, ${place.subLocality}, ${place.locality}";
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengambil lokasi.')));
    }
  }

  // --- PERUBAHAN WARNA TEKS DI SINI ---
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.navy, // <--- WARNA DIUBAH JADI BIRU TUA (NAVY)
          ),
        ),
      );
  // -------------------------------------

  InputDecoration _deco(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(color: const Color(0xFFA7ADBA), fontSize: 13),
      prefixIcon: icon == null ? null : Icon(icon, color: AppColors.navy, size: 20),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Booking Layanan'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Tanggal & Waktu'),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              onTap: _pickDate,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.primary),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        tanggalLengkap(_date),
                                        style: GoogleFonts.inter(
                                          fontSize: 14, 
                                          fontWeight: FontWeight.w600, 
                                          color: AppColors.navy
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
                                  ],
                                ),
                              ),
                            ),
                            Divider(height: 1, color: Colors.grey.shade200),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule, size: 20, color: AppColors.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _slot,
                                        isExpanded: true,
                                        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
                                        style: GoogleFonts.inter(
                                          fontSize: 14, 
                                          fontWeight: FontWeight.w600, 
                                          color: AppColors.navy
                                        ),
                                        items: [for (final s in _slots) DropdownMenuItem(value: s, child: Text(s))],
                                        onChanged: (v) { if (v != null) setState(() => _slot = v); },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      _label('Preferensi Petugas'),
                      Row(
                        children: [
                          for (var i = 0; i < _petugas.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _pref = _petugas[i]),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: _pref == _petugas[i] ? AppColors.primary : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: _pref == _petugas[i] ? AppColors.primary : Colors.grey.shade300,
                                    ),
                                    boxShadow: _pref == _petugas[i] ? [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.3), 
                                        blurRadius: 8, 
                                        offset: const Offset(0, 4)
                                      )
                                    ] : [],
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        _petugasIcons[i], 
                                        size: 28, 
                                        color: _pref == _petugas[i] ? Colors.white : Colors.grey.shade500
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _petugas[i],
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: _pref == _petugas[i] ? FontWeight.bold : FontWeight.w500,
                                          color: _pref == _petugas[i] ? Colors.white : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      _label('Alamat Kos'),
                      TextFormField(
                        controller: _addressC,
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.navy),
                        decoration: _deco('Jl. Contoh No. 1, Surabaya', icon: Icons.location_on_outlined).copyWith(
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.my_location, color: AppColors.primary, size: 20),
                                tooltip: 'Lokasi Saat Ini',
                                onPressed: _getCurrentLocation,
                              ),
                              IconButton(
                                icon: const Icon(Icons.map_outlined, color: AppColors.primary, size: 20),
                                tooltip: 'Pilih dari Peta',
                                onPressed: () async {
                                  final selectedAddress = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const MapPickerScreen()),
                                  );
                                  if (selectedAddress != null) {
                                    setState(() => _addressC.text = selectedAddress);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Alamat kos wajib diisi' : null,
                      ),

                      _label('Catatan Tambahan (Opsional)'),
                      TextFormField(
                        controller: _notesC,
                        maxLines: 4,
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.navy),
                        decoration: _deco('Contoh: pintu samping...'),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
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
                child: PrimaryButton(
                  label: 'Lanjut ke Pembayaran',
                  onPressed: _next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}