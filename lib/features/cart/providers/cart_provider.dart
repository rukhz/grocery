import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/models/product.dart';

class CartNotifier extends StateNotifier<Map<String, int>> {
  CartNotifier() : super({});

  void addToCart(Product product) {
    final key = product.id.toString();
    state = {
      ...state,
      key: (state[key] ?? 0) + 1,
    };
  }

  void removeFromCart(Product product) {
    final key = product.id.toString();
    if (!state.containsKey(key)) return;

    final currentQty = state[key]!;
    if (currentQty <= 1) {
      final newState = Map<String, int>.from(state);
      newState.remove(key);
      state = newState;
    } else {
      state = {
        ...state,
        key: currentQty - 1,
      };
    }
  }

  void updateQuantity(Product product, int qty) {
    final key = product.id.toString();
    if (qty <= 0) {
      final newState = Map<String, int>.from(state);
      newState.remove(key);
      state = newState;
    } else {
      state = {
        ...state,
        key: qty,
      };
    }
  }

  void clearCart() {
    state = {};
  }

  int getProductQuantity(String productId) {
    return state[productId] ?? 0;
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, Map<String, int>>((ref) {
  return CartNotifier();
});

// A provider to calculate total items in the cart
final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.values.fold(0, (sum, qty) => sum + qty);
});
