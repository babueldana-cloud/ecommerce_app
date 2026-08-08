import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_error_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/product_card.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;

    final category = arguments is String ? arguments : 'all';

    final productProvider = Provider.of<ProductProvider>(context);
    final cartProvider = Provider.of<CartProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          category == 'all'
              ? 'All Products'
              : category.toUpperCase(),
        ),
      ),
      body: _buildCategoryBody(
        context,
        productProvider,
        cartProvider,
        category,
      ),
    );
  }

  Widget _buildCategoryBody(
    BuildContext context,
    ProductProvider productProvider,
    CartProvider cartProvider,
    String category,
  ) {
    if (productProvider.isLoading) {
      return LoadingWidget(
        message: 'Loading $category items...',
      );
    }

    if (productProvider.errorMessage != null) {
      return CustomErrorWidget(
        message: productProvider.errorMessage!,
        onRetry: () {
          productProvider.selectCategory(category);
        },
      );
    }

    final products = productProvider.products;

    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 50,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No products available in this category.',
            ),
          ],
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;

    if (screenWidth >= 900) {
      crossAxisCount = 4;
    } else if (screenWidth >= 600) {
      crossAxisCount = 3;
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return ProductCard(
          product: product,
          onTap: () {
            Navigator.pushNamed(
              context,
              '/product_details',
              arguments: product,
            );
          },
          onAddToCart: () async {
            await cartProvider.addItem(product);

            if (!context.mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${product.title} added to cart!',
                ),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        );
      },
    );
  }
}