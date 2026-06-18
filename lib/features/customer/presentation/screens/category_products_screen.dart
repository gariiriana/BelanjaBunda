import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:belanjabunda/core/theme/colors.dart';
import 'package:belanjabunda/features/customer/presentation/providers/catalog_provider.dart';
import 'package:belanjabunda/features/customer/presentation/screens/customer_home_screen.dart';

class CategoryProductsScreen extends ConsumerStatefulWidget {
  final String categoryId;
  const CategoryProductsScreen({super.key, required this.categoryId});

  @override
  ConsumerState<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends ConsumerState<CategoryProductsScreen> {
  String _selectedTab = 'Semua';

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final productsStream = ref.watch(productsProvider);

    final currentCategory = categories.firstWhere(
      (c) => c.id == widget.categoryId,
      orElse: () => CategoryModel(id: widget.categoryId, name: 'Kategori', icon: '🛍️'),
    );

    final tabs = ['Semua', 'Terpopuler', 'Diskon', 'Baru'];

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
        title: Text(
          currentCategory.name,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: AppColors.primary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.primary),
            onPressed: () => context.go('/customer'), // Navigates to customer tabs
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Tabs Horizontal list
          Container(
            height: 56,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: tabs.length,
              itemBuilder: (context, index) {
                final tab = tabs[index];
                final isSelected = _selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () => setState(() => _selectedTab = tab),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tab,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textGrey,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          
          // Products Grid
          Expanded(
            child: productsStream.when(
              data: (products) {
                var categoryProducts = products.where((p) => p.categoryId == widget.categoryId).toList();

                if (_selectedTab == 'Diskon') {
                  categoryProducts = categoryProducts.where((p) => p.isFlashSale).toList();
                }

                if (categoryProducts.isEmpty) {
                  return const Center(
                    child: Text(
                      'Produk tidak ditemukan.',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: categoryProducts.length,
                  itemBuilder: (context, index) {
                    // Reusing the public ProductCard from customer_home_screen
                    return ProductCard(product: categoryProducts[index]);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (err, stack) => Center(
                child: Text('Gagal memuat produk: $err'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
