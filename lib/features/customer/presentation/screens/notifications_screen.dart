import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:belanjabunda/core/theme/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listNotifications = [
      {
        'title': 'Promo Spesial Bunda!',
        'subtitle': 'Dapatkan diskon 20% untuk semua sayuran segar hari ini. Belanja sekarang sebelum kehabisan!',
        'time': 'Baru Saja',
        'type': 'promo',
      },
      {
        'title': 'Pesanan Sedang Dikirim',
        'subtitle': 'Hore! Kurir "Bunda Siska" sedang membawa pesanan Anda. Estimasi tiba dalam 15-30 menit.',
        'time': 'Kemarin',
        'type': 'delivery',
      },
      {
        'title': 'Keamanan Akun',
        'subtitle': 'Kata sandi Anda telah diperbarui dengan aman. Hubungi Customer Service jika bukan Anda.',
        'time': 'Kemarin',
        'type': 'security',
      },
      {
        'title': 'Paket Hemat Mingguan',
        'subtitle': 'Dapatkan paket beras premium 5kg + minyak 2L seharga Rp79.000 saja. Cek menu Paket Hemat.',
        'time': 'Minggu Lalu',
        'type': 'promo',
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
          'Notifikasi',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: listNotifications.length,
        separatorBuilder: (context, index) => const Divider(color: AppColors.divider, height: 1),
        itemBuilder: (context, index) {
          final item = listNotifications[index];
          
          IconData icon;
          Color iconColor;
          Color bgColor;

          switch (item['type']) {
            case 'promo':
              icon = Icons.discount_rounded;
              iconColor = AppColors.secondaryDark;
              bgColor = AppColors.secondaryMint;
              break;
            case 'delivery':
              icon = Icons.local_shipping_rounded;
              iconColor = AppColors.info;
              bgColor = const Color(0xffe3f2fd);
              break;
            case 'security':
              icon = Icons.security_rounded;
              iconColor = AppColors.success;
              bgColor = AppColors.primaryMint;
              break;
            default:
              icon = Icons.notifications_rounded;
              iconColor = AppColors.primary;
              bgColor = AppColors.primaryMint;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Circular icon tag
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item['title']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            item['time']!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['subtitle']!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
