import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:belanjabunda/core/theme/colors.dart';
import 'package:belanjabunda/core/utils/image_utils.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';
import 'package:belanjabunda/features/customer/presentation/providers/order_provider.dart';

class CourierDashboardScreen extends ConsumerStatefulWidget {
  const CourierDashboardScreen({super.key});

  @override
  ConsumerState<CourierDashboardScreen> createState() => _CourierDashboardScreenState();
}

class _CourierDashboardScreenState extends ConsumerState<CourierDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const _ActiveOrdersTab(),
      const _AvailableOrdersTab(),
      const _CourierStatsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kurir BelanjaBunda',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: AppColors.primary),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded, color: AppColors.primary),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.delivery_dining_outlined),
            activeIcon: Icon(Icons.delivery_dining),
            label: 'Pengantaran Aktif',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Order Tersedia',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on_outlined),
            activeIcon: Icon(Icons.monetization_on),
            label: 'Pendapatan',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// ACTIVE ORDERS TAB
// ==========================================
class _ActiveOrdersTab extends ConsumerWidget {
  const _ActiveOrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final ordersStream = ref.watch(ordersStreamProvider);
    final user = authState is Authenticated ? authState.user : null;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return ordersStream.when(
      data: (orders) {
        final activeList = orders
            .where((o) =>
                o.courierId == user.uid &&
                o.orderStatus != 'completed' &&
                o.orderStatus != 'delivered' &&
                o.orderStatus != 'cancelled')
            .toList();

        if (activeList.isEmpty) {
          return const Center(
            child: Text(
              'Tidak ada pengantaran aktif saat ini.',
              style: TextStyle(color: AppColors.textGrey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: activeList.length,
          itemBuilder: (context, index) {
            final order = activeList[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order.orderId.substring(0, 6).toUpperCase()}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.orderStatus.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      'Tujuan Kirim:',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textGrey),
                    ),
                    Text(order.address, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 12),
                    Text(
                      'Catatan: ${order.notes.isNotEmpty ? order.notes : "-"}',
                      style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.textGrey),
                    ),
                    const Divider(height: 24),
                    Text(
                      'Total Belanja: Rp ${order.totalPrice.toStringAsFixed(0)} (Bayar COD)',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondaryDark),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(context, ref, order),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildActionButton(BuildContext context, WidgetRef ref, OrderModel order) {
    final service = ref.read(orderServiceProvider);

    switch (order.orderStatus) {
      case 'assigned':
        return ElevatedButton(
          onPressed: () => service.updateOrderStatus(order.orderId, 'shopping'),
          child: const Text('Mulai Belanja di Pasar'),
        );
      case 'shopping':
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
          onPressed: () => service.updateOrderStatus(order.orderId, 'picked_up'),
          child: const Text('Selesai Belanja & Masuk Box'),
        );
      case 'picked_up':
        return ElevatedButton(
          onPressed: () => service.updateOrderStatus(order.orderId, 'on_delivery'),
          child: const Text('Mulai Pengantaran ke Rumah'),
        );
      case 'on_delivery':
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => _ConfirmDeliveryDialog(
                orderId: order.orderId,
                service: service,
              ),
            );
          },
          child: const Text('Pesanan Diterima (Selesai)'),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// ==========================================
// AVAILABLE ORDERS TAB
// ==========================================
class _AvailableOrdersTab extends ConsumerWidget {
  const _AvailableOrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersStream = ref.watch(ordersStreamProvider);
    final authState = ref.watch(authProvider);
    final user = authState is Authenticated ? authState.user : null;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return ordersStream.when(
      data: (orders) {
        final availableList = orders
            .where((o) => o.orderStatus == 'pending' && o.courierId.isEmpty)
            .toList();

        if (availableList.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada order tersedia di area Sukabumi.',
              style: TextStyle(color: AppColors.textGrey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: availableList.length,
          itemBuilder: (context, index) {
            final order = availableList[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order Baru #${order.orderId.substring(0, 6).toUpperCase()}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Text(
                          'Flat Ongkir Rp 3.000',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                        )
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      'Tujuan Kirim:',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textGrey),
                    ),
                    Text(order.address, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 12),
                    Text(
                      'Jumlah barang: ${order.items.length} item',
                      style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                    const Divider(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(orderServiceProvider).assignCourier(
                              order.orderId,
                              user.uid,
                              user.fullName,
                              user.phoneNumber,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order berhasil diambil! Masuk ke Pengantaran Aktif.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      child: const Text('Ambil Orderan ini'),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}

// ==========================================
// COURIER STATS TAB
// ==========================================
class _CourierStatsTab extends ConsumerWidget {
  const _CourierStatsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final ordersStream = ref.watch(ordersStreamProvider);
    final user = authState is Authenticated ? authState.user : null;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return ordersStream.when(
      data: (orders) {
        final courierDeliveredOrders = orders
            .where((o) => o.courierId == user.uid && (o.orderStatus == 'delivered' || o.orderStatus == 'completed'))
            .toList();

        final totalEarnings = courierDeliveredOrders.length * 3000.0; // flat fee

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ringkasan Pendapatan Kurir',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Card(
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text(
                        'TOTAL PENDAPATAN',
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${totalEarnings.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Berdasarkan ${courierDeliveredOrders.length} kiriman selesai',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Statistik Kerja',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.check_circle_outline, color: AppColors.primary),
                title: const Text('Pengiriman Selesai'),
                trailing: Text(
                  '${courierDeliveredOrders.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delivery_dining_outlined, color: AppColors.secondary),
                title: const Text('Flat Komisi Per Order'),
                trailing: const Text(
                  'Rp 3.000',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const Divider(),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}

// ==========================================
// CONFIRM DELIVERY WITH PHOTO DIALOG
// ==========================================
class _ConfirmDeliveryDialog extends StatefulWidget {
  final String orderId;
  final OrderService service;

  const _ConfirmDeliveryDialog({
    required this.orderId,
    required this.service,
  });

  @override
  State<_ConfirmDeliveryDialog> createState() => _ConfirmDeliveryDialogState();
}

class _ConfirmDeliveryDialogState extends State<_ConfirmDeliveryDialog> {
  final ImagePicker _picker = ImagePicker();
  String? _base64Image;
  String? _errorMessage;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 50,
      );

      if (image != null) {
        final file = File(image.path);
        final base64String = await ImageUtils.fileToBase64(file);
        setState(() {
          _base64Image = base64String;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _useDummyPhoto() {
    setState(() {
      // Tiny transparent base64 image (valid PNG format)
      _base64Image = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Konfirmasi Pengiriman'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Silakan ambil foto bukti pengantaran sebagai Proof of Delivery (POD).',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (_base64Image != null) ...[
              Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.memory(
                  base64Decode(_base64Image!),
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Estimasi Ukuran: ${ImageUtils.getBase64SizeInMB(_base64Image!).toStringAsFixed(2)} MB (Maks: 1.00 MB)',
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _useDummyPhoto,
                child: const Text('Gunakan Foto Simulasi (Dummy)', style: TextStyle(fontSize: 12)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: (_base64Image == null || _isLoading)
              ? null
              : () {
                  widget.service.completeOrderWithProof(widget.orderId, _base64Image!);
                  Navigator.pop(context);
                },
          child: const Text('Ya, Selesai'),
        ),
      ],
    );
  }
}
