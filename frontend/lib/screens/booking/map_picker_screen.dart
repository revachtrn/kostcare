import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();
  final LatLng _center = const LatLng(-7.2575, 112.7521);
  String _address = 'Mencari alamat awal...';
  bool _isLoading = true;
  Timer? _debounce;

  final TextEditingController _searchC = TextEditingController();
  bool _isSearching = false;

  Future<void> _getAddress(LatLng position) async {
    setState(() {
      _isLoading = true;
      _address = 'Mencari alamat...';
    });

    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1');
      
      final response = await http.get(url, headers: {
        'User-Agent': 'KostCareApp/1.0'
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['display_name'] != null) {
          setState(() {
            _address = data['display_name'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _address = 'Alamat tidak ditemukan';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _address = 'Gagal mengambil alamat (Server)';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _address = 'Gagal mengambil alamat (Cek Koneksi)';
        _isLoading = false;
      });
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) return;

    setState(() => _isSearching = true);
    FocusScope.of(context).unfocus();

    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1');
      
      final response = await http.get(url, headers: {
        'User-Agent': 'KostCareApp/1.0'
      });

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        
        if (data.isNotEmpty) {
          double lat = double.parse(data[0]['lat']);
          double lon = double.parse(data[0]['lon']);
          LatLng newLocation = LatLng(lat, lon);

          _mapController.move(newLocation, 16);
          _getAddress(newLocation);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lokasi tidak ditemukan.', style: GoogleFonts.inter()),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencari lokasi.', style: GoogleFonts.inter()),
          ),
        );
      }
    } finally {
      setState(() => _isSearching = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController.dispose();
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Pilih Lokasi Kos', 
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700, 
            fontSize: 16,
            color: AppColors.navy,
          ),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 16,
              onMapReady: () {
                _getAddress(_center); 
              },
              onPositionChanged: (position, hasGesture) {
                if (hasGesture) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 1000), () {
                    if (position.center != null) {
                      _getAddress(position.center!);
                    }
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.kostcare',
              ),
            ],
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 35),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: -5,
                    child: Container(
                      width: 20,
                      height: 8,
                      decoration: BoxDecoration(
                        // FIXED: withValues
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.location_on, 
                    size: 50, 
                    color: AppColors.primary,
                  ),
                  Positioned(
                    top: 12,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    // FIXED: withValues
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchC,
                textInputAction: TextInputAction.search,
                onSubmitted: _searchLocation,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.navy),
                decoration: InputDecoration(
                  hintText: 'Cari nama jalan / daerah...',
                  hintStyle: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade400),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  suffixIcon: _isSearching 
                      ? const Padding(
                          padding: EdgeInsets.all(14.0),
                          child: SizedBox(
                            height: 16, width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          ),
                        )
                      : ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _searchC,
                          builder: (context, value, child) {
                            if (value.text.isEmpty) return const SizedBox();
                            return IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                              onPressed: () {
                                _searchC.clear();
                                FocusScope.of(context).unfocus();
                              },
                            );
                          },
                        ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    // FIXED: withValues
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12.0),
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    ),
                  Text(
                    _address,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14, 
                      fontWeight: FontWeight.w600, 
                      color: AppColors.navy,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (_isLoading || _address.contains('Gagal') || _address.contains('tidak ditemukan') || _address.contains('Mencari'))
                          ? null
                          : () => Navigator.pop(context, _address),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Gunakan Alamat Ini', 
                        style: GoogleFonts.inter(
                          color: _isLoading ? Colors.grey : Colors.white, 
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        )
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}