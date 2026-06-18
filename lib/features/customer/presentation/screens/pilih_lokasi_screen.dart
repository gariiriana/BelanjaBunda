import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:belanjabunda/core/theme/colors.dart';

class PilihLokasiScreen extends StatelessWidget {
  const PilihLokasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listAddresses = [
      {
        'title': 'Bunda Anis',
        'address': 'Jl. Ahmad Yani No. 123, Kel. Kebonjati, Kec. Cikole, Sukabumi, Jawa Barat 43111',
        'phone': '0812-3456-7890',
        'isDefault': true,
      },
      {
        'title': 'Kantor (Resepsionis)',
        'address': 'Gedung Sentra Bisnis, Lantai 3 Blok B-2, Jl. R.E. Martadinata No. 45, Sukabumi',
        'phone': '0857-1234-5678',
        'isDefault': false,
      },
      {
        'title': 'Apartemen (Kak Siska)',
        'address': 'Apartemen Green Valley, Tower C Lt. 12 No. 05, Jl. Bhayangkara, Sukabumi',
        'phone': '0888-9999-1111',
        'isDefault': false,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Pilih Lokasi',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search address bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Cari area, nama jalan, atau gedung...',
                  hintStyle: TextStyle(color: AppColors.textLight, fontSize: 13),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  prefixIcon: Icon(Icons.location_on_rounded, color: AppColors.primary),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Alamat Tersimpan',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.textDark,
              ),
            ),
          ),
          
          // Address list items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: listAddresses.length,
              itemBuilder: (context, index) {
                final item = listAddresses[index];
                final isDefault = item['isDefault'] as bool;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDefault ? AppColors.primaryMint : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDefault ? AppColors.primary : AppColors.border,
                      width: isDefault ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item['title'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Utama',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['address'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['phone'] as String,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Bottom button: Tambah Alamat Baru
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_location_alt_rounded, color: AppColors.primary),
                label: const Text(
                  'Tambah Alamat Baru',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
