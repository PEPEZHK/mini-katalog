import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../models/product.dart';

class DetailScreenArgs {
  const DetailScreenArgs({
    required this.product,
    required this.categoryName,
    required this.onAddToCart,
  });

  final Product product;
  final String categoryName;
  final VoidCallback onAddToCart;
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.args});

  final DetailScreenArgs args;

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);
    final theme = Theme.of(context);
    final product = args.product;

    return Scaffold(
      appBar: AppBar(title: Text(app.text('productDetailTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1.6,
                child: product.imageUrl.isNotEmpty
                    ? Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const ColoredBox(
                            color: Color(0xFFE2E8F0),
                            child: Icon(Icons.image_not_supported),
                          );
                        },
                      )
                    : const ColoredBox(
                        color: Color(0xFFE2E8F0),
                        child: Icon(Icons.photo),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _MetaRow(label: app.text('categoryLabel'), value: args.categoryName),
                  _MetaRow(
                    label: app.text('priceLabel'),
                    value: '\$${product.price.toStringAsFixed(2)}',
                  ),
                  _MetaRow(label: app.text('stockLabel'), value: '${product.stock}'),
                  const SizedBox(height: 12),
                  Text(
                    product.description,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: Text(app.text('addToCart')),
            onPressed: () {
              args.onAddToCart();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(app.text('addedToCart'))));
            },
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              '$label:',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
