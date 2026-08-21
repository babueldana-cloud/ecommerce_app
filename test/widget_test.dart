import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ecommerce_app/main.dart';
import 'package:ecommerce_app/providers/auth_provider.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/providers/product_provider.dart';
import 'package:ecommerce_app/services/api_service.dart';
import 'package:ecommerce_app/services/storage_service.dart';

void main() {
  testWidgets('E-commerce app loads successfully', (WidgetTester tester) async {
    final apiService = ApiService();
    final storageService = StorageService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => ProductProvider(
              apiService: apiService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => CartProvider(
              storageService: storageService,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Allow the splash screen's 1.5 second timer to complete.
    await tester.pump(const Duration(milliseconds: 1600));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}