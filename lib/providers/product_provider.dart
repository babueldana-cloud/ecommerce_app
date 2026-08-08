import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService;

  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];

  String _selectedCategory = 'all';
  String _searchQuery = '';

  bool _isLoading = false;
  String? _errorMessage;

  ProductProvider({
    required ApiService apiService,
  }) : _apiService = apiService;

  List<Product> get products {
    if (_searchQuery.isEmpty) {
      return _filteredProducts;
    }

    return _getSearchedProducts();
  }

  List<String> get categories => _categories;

  String get selectedCategory => _selectedCategory;

  String get searchQuery => _searchQuery;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> fetchProductsAndCategories() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getProducts(),
        _apiService.getCategories(),
      ]);

      _products = results[0] as List<Product>;
      _categories = results[1] as List<String>;

      _filteredProducts = List<Product>.from(_products);

      _selectedCategory = 'all';
      _searchQuery = '';
    } catch (e) {
      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String category) async {
    _selectedCategory = category;
    _searchQuery = '';
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      if (category == 'all') {
        _filteredProducts = List<Product>.from(_products);
      } else {
        _filteredProducts =
            await _apiService.getProductsByCategory(category);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchProducts(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  List<Product> _getSearchedProducts() {
    final query = _searchQuery.toLowerCase().trim();

    return _filteredProducts.where((product) {
      return product.title.toLowerCase().contains(query);
    }).toList();
  }
}