import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  Future<String> login(
    String username,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          'https://fakestoreapi.com/auth/login',
        ),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        final data = jsonDecode(response.body);

        final token = data['token'];

        if (token != null &&
            token.toString().isNotEmpty) {
          return token.toString();
        }

        throw Exception(
          'Token was not returned',
        );
      } else {
        throw Exception(
          'Login failed. Server returned ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception(
        'Login failed: $e',
      );
    }
  }

  Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/products',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data =
            jsonDecode(response.body);

        return data
            .map(
              (product) =>
                  Product.fromJson(product),
            )
            .toList();
      } else {
        throw Exception(
          'Failed to load products',
        );
      }
    } catch (e) {
      throw Exception(
        'Products error: $e',
      );
    }
  }

  Future<Product> getProduct(int id) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/products/$id',
        ),
      );

      if (response.statusCode == 200) {
        return Product.fromJson(
          jsonDecode(response.body),
        );
      } else {
        throw Exception(
          'Product not found',
        );
      }
    } catch (e) {
      throw Exception(
        'Product error: $e',
      );
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/products/categories',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data =
            jsonDecode(response.body);

        return data
            .map(
              (e) => e.toString(),
            )
            .toList();
      } else {
        throw Exception(
          'Failed to load categories',
        );
      }
    } catch (e) {
      throw Exception(
        'Category error: $e',
      );
    }
  }

  Future<List<Product>> getProductsByCategory(
    String category,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/products/category/$category',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data =
            jsonDecode(response.body);

        return data
            .map(
              (product) =>
                  Product.fromJson(product),
            )
            .toList();
      } else {
        throw Exception(
          'Failed to load category products',
        );
      }
    } catch (e) {
      throw Exception(
        'Category products error: $e',
      );
    }
  }

  Future<User> getUser(int id) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/users/$id',
        ),
      );

      if (response.statusCode == 200) {
        return User.fromJson(
          jsonDecode(response.body),
        );
      } else {
        throw Exception(
          'User not found',
        );
      }
    } catch (e) {
      throw Exception(
        'User error: $e',
      );
    }
  }
}