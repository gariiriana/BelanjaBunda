import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:belanjabunda/features/customer/presentation/providers/catalog_provider.dart';

class CartItem {
  final ProductModel product;
  final int quantity;
  final String note;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.note = '',
  });

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
    String? note,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }

  double get totalPrice {
    final activePrice = product.isFlashSale ? product.discountPrice : product.price;
    return activePrice * quantity;
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addToCart(ProductModel product, {int quantity = 1, String note = ''}) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existingItem.copyWith(
          quantity: existingItem.quantity + quantity,
          note: note.isNotEmpty ? note : existingItem.note,
        ),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: quantity, note: note)];
    }
  }

  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }
    state = state.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();
  }

  void updateNote(String productId, String newNote) {
    state = state.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(note: newNote);
      }
      return item;
    }).toList();
  }

  void removeFromCart(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void clearCart() {
    state = [];
  }

  double get subtotal => state.fold(0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => 3000.0; // Flat Rp 3.000 delivery fee
  double get total => subtotal + deliveryFee;
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
