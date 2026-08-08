import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _cartKey = 'saved_cart';

  Future<bool> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(_tokenKey);
  }

  Future<bool> saveCart(List<CartItem> cartItems) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(cartItems.map((item) => item.toJson()).toList());
    return await prefs.setString(_cartKey, jsonString);
  }

  Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_cartKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => CartItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(_cartKey);
  }
}