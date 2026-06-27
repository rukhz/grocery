import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_app/features/cart/providers/cart_provider.dart';
import 'package:grocery_app/data/services/mock_api_service.dart';

void main() {
  test('CartProvider initial state and operations test', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Read initial total count
    expect(container.read(cartCountProvider), 0);

    // Fetch first mock product (e.g. Organic Bananas)
    final product = MockApiService.allProducts.first;

    // Add to cart
    container.read(cartProvider.notifier).addToCart(product);
    expect(container.read(cartCountProvider), 1);
    expect(container.read(cartProvider)[product.id.toString()], 1);

    // Increment again
    container.read(cartProvider.notifier).addToCart(product);
    expect(container.read(cartCountProvider), 2);
    expect(container.read(cartProvider)[product.id.toString()], 2);

    // Remove from cart
    container.read(cartProvider.notifier).removeFromCart(product);
    expect(container.read(cartCountProvider), 1);
    expect(container.read(cartProvider)[product.id.toString()], 1);
  });
}
