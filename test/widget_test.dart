import 'package:b_commerce/models/product.dart';
import 'package:b_commerce/main.dart';
import 'package:b_commerce/screens/home_screen.dart';
import 'package:b_commerce/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:b_commerce/providers/cart_provider.dart';

void main() {
  testWidgets('B-Commerce app renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CartProvider(),
        child: const BCommerceApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Search products'), findsOneWidget);
    expect(find.text('Cart total'), findsOneWidget);
    expect(find.text('UGX 0'), findsOneWidget);
  });

  testWidgets('shows local products when the API request fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CartProvider(),
        child: const BCommerceApp(
          home: HomeScreen(apiService: _UnavailableApiService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Showing local demo products.'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Smartphone'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Shoes'), findsOneWidget);
  });
}

class _UnavailableApiService extends ApiService {
  const _UnavailableApiService();

  @override
  Future<List<Product>> fetchProducts() async {
    throw Exception('Test API unavailable');
  }
}
