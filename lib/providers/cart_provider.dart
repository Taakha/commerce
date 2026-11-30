import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;

  CartItem withQuantity(int value) =>
      CartItem(product: product, quantity: value);

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    final rawQuantity = json['quantity'];
    if (rawProduct is! Map || rawQuantity is! int || rawQuantity <= 0) {
      throw const FormatException('Saved cart item is invalid.');
    }
    return CartItem(
      product: Product.fromJson(Map<String, dynamic>.from(rawProduct)),
      quantity: rawQuantity,
    );
  }
}

class CartProvider extends ChangeNotifier {
  static const _storageKey = 'cart';

  final Map<String, CartItem> _items = {};
  Future<void> _saveQueue = Future<void>.value();
  String? _loadWarning;

  Map<String, CartItem> get items => Map.unmodifiable(_items);
  int get totalItems =>
      _items.values.fold(0, (total, item) => total + item.quantity);
  double get totalPrice =>
      _items.values.fold(0, (total, item) => total + item.subtotal);

  String? takeLoadWarning() {
    final warning = _loadWarning;
    _loadWarning = null;
    return warning;
  }

  Future<void> loadCart() async {
    final preferences = await SharedPreferences.getInstance();
    final savedCart = preferences.getString(_storageKey);
    if (savedCart == null) return;

    try {
      final decoded = jsonDecode(savedCart);
      if (decoded is! List) {
        throw const FormatException('Saved cart is not a list.');
      }

      final restoredItems = <String, CartItem>{};
      for (final rawItem in decoded) {
        if (rawItem is! Map) {
          throw const FormatException('Saved cart contains an invalid item.');
        }
        final item = CartItem.fromJson(Map<String, dynamic>.from(rawItem));
        if (item.quantity > item.product.stock) {
          throw const FormatException(
            'Saved cart contains a quantity above available stock.',
          );
        }
        restoredItems[item.product.id] = item;
      }

      _items
        ..clear()
        ..addAll(restoredItems);
      notifyListeners();
    } on FormatException {
      _items.clear();
      _loadWarning = 'Saved cart data was invalid and has been cleared. Please add items again.';
      await preferences.remove(_storageKey);
      notifyListeners();
    }
  }

  Future<void> addToCart(Product product) async {
    final current = _items[product.id]?.quantity ?? 0;
    if (product.stock <= current) return;
    _items[product.id] = CartItem(product: product, quantity: current + 1);
    notifyListeners();
    await _saveCart();
  }

  Future<void> increaseQuantity(String productId) async {
    final item = _items[productId];
    if (item == null || item.quantity >= item.product.stock) return;
    _items[productId] = item.withQuantity(item.quantity + 1);
    notifyListeners();
    await _saveCart();
  }

  Future<void> decreaseQuantity(String productId) async {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = item.withQuantity(item.quantity - 1);
    }
    notifyListeners();
    await _saveCart();
  }

  Future<void> removeItem(String productId) async {
    if (_items.remove(productId) == null) return;
    notifyListeners();
    await _saveCart();
  }

  Future<void> clearCart() async {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    await _saveCart();
  }

  Future<void> _saveCart() {
    final snapshot = jsonEncode(
      _items.values.map((item) => item.toJson()).toList(),
    );
    final operation = _saveQueue.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(_storageKey, snapshot);
      if (!saved) {
        throw StateError('The cart could not be saved to this device.');
      }
    });
    _saveQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return operation;
  }
}
