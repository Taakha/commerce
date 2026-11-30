import 'package:b_commerce/models/product.dart';
import 'package:b_commerce/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('cart quantity and total persist across provider instances', () async {
    final product = Product(
      id: 'item-1',
      name: 'Test item',
      image: '',
      price: 2500,
      description: 'Test description',
      category: 'Test',
      stock: 2,
    );
    final firstCart = CartProvider();
    await firstCart.loadCart();

    await firstCart.addToCart(product);
    await firstCart.addToCart(product);
    await firstCart.addToCart(product);

    expect(firstCart.totalItems, 2);
    expect(firstCart.totalPrice, 5000);

    final restoredCart = CartProvider();
    await restoredCart.loadCart();

    expect(restoredCart.totalItems, 2);
    expect(restoredCart.totalPrice, 5000);
    expect(restoredCart.items['item-1']?.quantity, 2);
  });
}
