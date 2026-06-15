import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:belanjabunda/core/theme/colors.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';
import 'package:belanjabunda/features/customer/presentation/providers/catalog_provider.dart';
import 'package:belanjabunda/features/customer/presentation/providers/order_provider.dart';
import 'package:belanjabunda/features/customer/presentation/providers/shopping_request_provider.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const _OverviewTab(),
      const _AdminOrdersTab(),
      const _AdminProductsTab(),
      const _AdminShoppingRequestsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin BelanjaBunda',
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
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Ikhtisar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Titipan',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// OVERVIEW TAB
// ==========================================
class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersStream = ref.watch(ordersStreamProvider);

    return ordersStream.when(
      data: (orders) {
        final totalOrders = orders.length;
        final completedOrders = orders.where((o) => o.orderStatus == 'completed' || o.orderStatus == 'delivered').toList();
        final revenue = completedOrders.fold(0.0, (sum, o) => sum + o.subtotal);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ringkasan Data BelanjaBunda',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              // Revenue Card
              Card(
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text(
                        'OMSET PENJUALAN',
                        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${revenue.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Mini statistics grid
              Row(
                children: [
                  Expanded(
                    child: _buildMiniCard('Pesanan Masuk', '$totalOrders', Icons.shopping_bag, Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMiniCard('Kurir Aktif', '5 Orang', Icons.delivery_dining, AppColors.secondary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              const Text(
                'Daftar Kurir BelanjaBunda',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildCourierList(),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildMiniCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourierList() {
    final list = [
      {'name': 'Asep Kurir 1', 'status': 'Aktif', 'phone': '0812-3456-7890'},
      {'name': 'Ujang Kurir 2', 'status': 'Mengirim', 'phone': '0821-4455-8899'},
      {'name': 'Dadang Kurir 3', 'status': 'Istirahat', 'phone': '0857-1122-3344'},
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final c = list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: const Icon(Icons.motorcycle, color: AppColors.primary),
            ),
            title: Text(c['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(c['phone']!),
            trailing: Chip(
              label: Text(c['status']!, style: const TextStyle(fontSize: 10)),
              backgroundColor: c['status'] == 'Aktif' || c['status'] == 'Mengirim'
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// ADMIN ORDERS TAB
// ==========================================
class _AdminOrdersTab extends ConsumerWidget {
  const _AdminOrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersStream = ref.watch(ordersStreamProvider);

    return ordersStream.when(
      data: (orders) {
        if (orders.isEmpty) {
          return const Center(child: Text('Belum ada pesanan masuk.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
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
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          order.orderStatus.toUpperCase(),
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        )
                      ],
                    ),
                    const Divider(height: 20),
                    Text('Alamat: ${order.address}'),
                    Text('Total: Rp ${order.totalPrice.toStringAsFixed(0)}'),
                    if (order.courierName.isNotEmpty)
                      Text('Kurir ditunjuk: ${order.courierName}'),
                    const SizedBox(height: 12),
                    if (order.courierId.isEmpty && order.orderStatus == 'pending')
                      ElevatedButton(
                        onPressed: () {
                          // Quick Assign to Asep Kurir 1 (development simulation)
                          ref.read(orderServiceProvider).assignCourier(
                                order.orderId,
                                'asep_uid',
                                'Asep Kurir 1',
                                '0812-3456-7890',
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kurir Asep ditugaskan untuk pesanan ini!'),
                            ),
                          );
                        },
                        child: const Text('Tugaskan Kurir Asep'),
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
// ADMIN PRODUCTS TAB
// ==========================================
class _AdminProductsTab extends ConsumerWidget {
  const _AdminProductsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsStream = ref.watch(productsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Placeholder for adding new product
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fungsi Tambah Produk dapat diintegrasikan dengan Firestore.')),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: productsStream.when(
        data: (products) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Image.network(p.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Stok: ${p.stock} • Rp ${p.price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {},
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

// ==========================================
// ADMIN SHOPPING REQUESTS TAB
// ==========================================
class _AdminShoppingRequestsTab extends ConsumerStatefulWidget {
  const _AdminShoppingRequestsTab();

  @override
  ConsumerState<_AdminShoppingRequestsTab> createState() => _AdminShoppingRequestsTabState();
}

class _AdminShoppingRequestsTabState extends ConsumerState<_AdminShoppingRequestsTab> {
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestsStream = ref.watch(shoppingRequestsProvider);
    final service = ref.read(shoppingRequestServiceProvider);

    return requestsStream.when(
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(child: Text('Tidak ada permintaan titip belanja saat ini.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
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
                        const Text(
                          'Permintaan Titip Belanja',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          label: Text(req.status.toUpperCase(), style: const TextStyle(fontSize: 10)),
                          backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"${req.requestText}"',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 12),
                    if (req.estimatedPrice > 0)
                      Text(
                        'Estimasi Harga: Rp ${req.estimatedPrice.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    if (req.assignedCourierName.isNotEmpty)
                      Text('Kurir: ${req.assignedCourierName}'),
                    const Divider(height: 24),
                    if (req.status == 'pending') ...[
                      TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Estimasi Harga Total (Rp)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          final price = double.tryParse(_priceController.text.trim());
                          if (price != null && price > 0) {
                            service.estimatePrice(req.requestId, price);
                            _priceController.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Harga estimasi berhasil dikirim!')),
                            );
                          }
                        },
                        child: const Text('Kirim Estimasi Harga'),
                      )
                    ] else if (req.status == 'estimated') ...[
                      ElevatedButton(
                        onPressed: () {
                          // Quick assign to Asep Kurir 1
                          service.assignCourier(req.requestId, 'asep_uid', 'Asep Kurir 1');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kurir Asep ditunjuk untuk berbelanja!')),
                          );
                        },
                        child: const Text('Tugaskan Kurir Asep Belanja'),
                      )
                    ]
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
