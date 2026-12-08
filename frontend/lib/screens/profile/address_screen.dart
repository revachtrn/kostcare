import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/screen_header.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  late final TextEditingController _addressC;

  @override
  void initState() {
    super.initState();
    _addressC =
        TextEditingController(text: context.read<UserProvider>().address);
  }

  @override
  void dispose() {
    _addressC.dispose();
    super.dispose();
  }

  void _save() {
    context.read<UserProvider>().setAddress(_addressC.text);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alamat kos disimpan')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Alamat Kos'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Alamat Lengkap',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _addressC,
                      maxLines: 4,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.navy),
                      decoration: InputDecoration(
                        hintText: 'Jl. Contoh No. 1, Surabaya',
                        hintStyle: const TextStyle(
                            color: Color(0xFFA7ADBA), fontSize: 13),
                        filled: true,
                        fillColor: Colors.white,
                        border: border,
                        enabledBorder: border,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: PrimaryButton(label: 'Simpan', onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}