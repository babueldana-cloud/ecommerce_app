import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartProvider with ChangeNotifier {
  final StorageService _storageService;

  List<CartItem> _items = [];
  bool _isLoading = false;

  CartProvider({
    required StorageService storageService,
  }) : _storageService = storageService;

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isLoading => _isLoading;

  double get subtotal {
    return _items.fold(
      0.0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
  }

  int get totalQuantity {
    return _items.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      _items = await _storageService.getCart();
    } catch (_) {
      _items = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(
    Product product, [
    int quantity = 1,
  ]) async {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity,
        ),
      );
    }

    notifyListeners();
    await _storageService.saveCart(_items);
  }

  Future<void> removeItem(int productId) async {
    _items.removeWhere(
      (item) => item.product.id == productId,
    );

    notifyListeners();
    await _storageService.saveCart(_items);
  }

  Future<void> increaseQuantity(int productId) async {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
      await _storageService.saveCart(_items);
    }
  }

  Future<void> decreaseQuantity(int productId) async {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }

      notifyListeners();
      await _storageService.saveCart(_items);
    }
  }

  Future<void> clearCart() async {
    _items.clear();

    notifyListeners();

    await _storageService.clearCart();
  }
}