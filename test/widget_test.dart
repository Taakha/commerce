import 'package:b_commerce/main.dart';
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
}
