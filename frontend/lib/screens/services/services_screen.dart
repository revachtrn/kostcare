import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../data/dummy_data.dart';
import '../../providers/app_providers.dart';
import '../../widgets/ui_parts.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavProvider>();
    final list = dummyServices.where((s) {
      final okCategory =
          nav.serviceFilter == 'semua' || s.category == nav.serviceFilter;
      final okQuery = s.name.toLowerCase().contains(_query.toLowerCase());
      return okCategory && okQuery;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 14, bottom: 10),
            child: Text(
              'Layanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(
                        color: Color(0xFFA7ADBA), fontSize: 14),
                    prefixIcon: const Icon(Icons.search,
                        color: Color(0xFFA7ADBA), size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const PromoBanner(
                  title: 'Bersih, Nyaman,\ndan Hemat Waktu',
                  subtitle: '',
                  height: 110,
                  titleSize: 18,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  children: [
                    _FilterChip(
                      label: 'Semua',
                      selected: nav.serviceFilter == 'semua',
                      onTap: () => nav.setFilter('semua'),
                    ),
                    _FilterChip(
                      label: 'Cleaning',
                      selected: nav.serviceFilter == 'cleaning',
                      onTap: () => nav.setFilter('cleaning'),
                    ),
                    _FilterChip(
                      label: 'Laundry',
                      selected: nav.serviceFilter == 'laundry',
                      onTap: () => nav.setFilter('laundry'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text(
                        'Layanan tidak ditemukan',
                        style: TextStyle(color: Color(0xFF7C8594)),
                      ),
                    ),
                  ),
                for (final s in list)
                  ServiceCard(
                    service: s,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceDetailScreen(service: s),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.light,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.accent,
          ),
        ),
      ),
    );
  }
}