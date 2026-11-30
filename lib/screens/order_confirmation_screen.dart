import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart_total_bar.dart';

class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.address,
    required this.phone,
    required this.paymentMethod,
    required this.total,
  });

  final String address;
  final String phone;
  final String paymentMethod;
  final double total;

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  bool _isClearingCart = false;
  String? _clearError;

  Future<void> _continueShopping() async {
    setState(() {
      _isClearingCart = true;
      _clearError = null;
    });
    try {
      await context.read<CartProvider>().clearCart();
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isClearingCart = false;
        _clearError = 'Could not clear the saved cart: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmation')),
      bottomNavigationBar: const CartTotalBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 96, color: Colors.green),
              const SizedBox(height: 20),
              Text(
                'Order successfully placed!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delivery address: ${widget.address}'),
                      const SizedBox(height: 10),
                      Text('Phone number: ${widget.phone}'),
                      const SizedBox(height: 10),
                      Text('Payment method: ${widget.paymentMethod}'),
                      const SizedBox(height: 10),
                      Text(
                        'Total amount: UGX ${widget.total.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              if (_clearError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _clearError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isClearingCart ? null : _continueShopping,
                  child: _isClearingCart
                      ? const CircularProgressIndicator()
                      : const Text('Continue shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
