import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'detail_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _search = '';
  int? _categoryFilter;
  SortMode _sortMode = SortMode.nameAsc;

  List<Product> _visibleProducts(List<Product> products) {
    final query = _search.trim().toLowerCase();

    final filtered = products.where((product) {
      final bySearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      final byCategory =
          _categoryFilter == null || product.categoryId == _categoryFilter;

      return bySearch && byCategory;
    }).toList(growable: false);

    filtered.sort((a, b) {
      switch (_sortMode) {
        case SortMode.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case SortMode.priceAsc:
          return a.price.compareTo(b.price);
        case SortMode.priceDesc:
          return b.price.compareTo(a.price);
        case SortMode.stockAsc:
          return a.stock.compareTo(b.stock);
        case SortMode.stockDesc:
          return b.stock.compareTo(a.stock);
      }
    });

    return filtered;
  }

  Future<void> _openDetail(Product product, VoidCallback onAddToCart) async {
    final app = NovaStoreScope.of(context);
    final categoryName =
        app.categories[product.categoryId] ?? app.text('unknown');

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(
          args: DetailScreenArgs(
            product: product,
            categoryName: categoryName,
            onAddToCart: onAddToCart,
          ),
        ),
      ),
    );
  }

  void _logout() {
    final app = NovaStoreScope.of(context);
    app.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openCreateDialog() async {
    final app = NovaStoreScope.of(context);
    final result = await showDialog<_ProductFormResult>(
      context: context,
      builder: (_) => const _ProductFormDialog(),
    );

    if (!mounted || result == null) {
      return;
    }

    final errorKey = app.createProduct(
      name: result.name,
      description: result.description,
      priceText: result.priceText,
      stockText: result.stockText,
      categoryId: result.categoryId,
      imageUrl: result.imageUrl,
    );

    final message =
        errorKey == null ? app.text('productAdded') : app.text(errorKey);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEditDialog(Product product) async {
    final app = NovaStoreScope.of(context);
    final result = await showDialog<_ProductFormResult>(
      context: context,
      builder: (_) => _ProductFormDialog(product: product),
    );

    if (!mounted || result == null) {
      return;
    }

    final errorKey = app.updateProduct(
      productId: product.id,
      name: result.name,
      description: result.description,
      priceText: result.priceText,
      stockText: result.stockText,
      categoryId: result.categoryId,
      imageUrl: result.imageUrl,
    );

    final message =
        errorKey == null ? app.text('productUpdated') : app.text(errorKey);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteProduct(Product product) async {
    final app = NovaStoreScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(app.text('deleteProductTitle')),
          content:
              Text(app.text('deleteProductMessage', {'name': product.name})),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(app.text('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(app.text('confirmDelete')),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    if (!mounted) {
      return;
    }

    app.deleteProduct(product.id);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(app.text('productDeleted'))));
  }

  Widget _buildCategoryFilter(
    BuildContext context,
    List<MapEntry<int, String>> categories,
  ) {
    final app = NovaStoreScope.of(context);

    return DropdownButtonFormField<int?>(
      initialValue: _categoryFilter,
      isExpanded: true,
      decoration: InputDecoration(labelText: app.text('categoryLabel')),
      items: [
        DropdownMenuItem<int?>(
          value: null,
          child: Text(
            app.text('allCategories'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        ...categories.map(
          (entry) => DropdownMenuItem<int?>(
            value: entry.key,
            child: Text(
              entry.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: (value) {
        setState(() {
          _categoryFilter = value;
        });
      },
    );
  }

  Widget _buildSortFilter(BuildContext context) {
    final app = NovaStoreScope.of(context);

    return DropdownButtonFormField<SortMode>(
      initialValue: _sortMode,
      isExpanded: true,
      decoration: InputDecoration(labelText: app.text('sortLabel')),
      items: [
        DropdownMenuItem<SortMode>(
          value: SortMode.nameAsc,
          child: Text(app.text('sortNameAsc'),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem<SortMode>(
          value: SortMode.priceAsc,
          child: Text(app.text('sortPriceAsc'),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem<SortMode>(
          value: SortMode.priceDesc,
          child: Text(
            app.text('sortPriceDesc'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem<SortMode>(
          value: SortMode.stockAsc,
          child: Text(app.text('sortStockAsc'),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem<SortMode>(
          value: SortMode.stockDesc,
          child: Text(
            app.text('sortStockDesc'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: (value) {
        if (value == null) {
          return;
        }
        setState(() {
          _sortMode = value;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);
    final user = app.currentUser;

    if (user == null) {
      return Scaffold(body: Center(child: Text(app.text('loading'))));
    }

    final categories = app.categories.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final visibleProducts = _visibleProducts(app.products);
    final isAdmin = user.role == UserRole.admin;

    return Scaffold(
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: _openCreateDialog,
              icon: const Icon(Icons.add_rounded),
              label: Text(app.text('addProduct')),
            )
          : null,
      appBar: AppBar(
        title: Text(app.text('appTitle')),
        actions: [
          IconButton(
            tooltip: app.text('openSettings'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: app.text('logoutButton'),
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
        children: [
          _HeroPanel(
            user: user,
            total: app.products.length,
            visible: visibleProducts.length,
            cartCount: app.cartCount,
          ),
          if (!isAdmin) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF59E0B)),
              ),
              child: Text(
                app.text('viewerReadOnly'),
                style: const TextStyle(color: Color(0xFF92400E)),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: app.text('searchLabel'),
                      hintText: app.text('searchHint'),
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _search = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stackVertically = constraints.maxWidth < 420;

                      if (stackVertically) {
                        return Column(
                          children: [
                            _buildCategoryFilter(context, categories),
                            const SizedBox(height: 10),
                            _buildSortFilter(context),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(
                              child: _buildCategoryFilter(context, categories)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildSortFilter(context)),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (visibleProducts.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  app.text('noProductsMatched'),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...visibleProducts.map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ProductCard(
                  product: product,
                  categoryName:
                      app.categories[product.categoryId] ?? app.text('unknown'),
                  canManage: isAdmin,
                  onView: () {
                    _openDetail(product, app.addToCart);
                  },
                  onAddToCart: () {
                    app.addToCart();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                        SnackBar(content: Text(app.text('addedToCart'))));
                  },
                  onEdit: () {
                    _openEditDialog(product);
                  },
                  onDelete: () {
                    _deleteProduct(product);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.user,
    required this.total,
    required this.visible,
    required this.cartCount,
  });

  final SessionUser user;
  final int total;
  final int visible;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            app.text('dashboardTitle'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            app.text('dashboardSubtitle'),
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(label: '${app.text('recordsCount')}: $visible/$total'),
              _StatChip(label: app.text('cartCount', {'count': '$cartCount'})),
              _StatChip(
                  label:
                      '${app.text('roleLabel')}: ${app.text(app.roleTextKey)}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${app.text('signedInAs')}: ${user.email}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ProductFormResult {
  const _ProductFormResult({
    required this.name,
    required this.description,
    required this.priceText,
    required this.stockText,
    required this.categoryId,
    required this.imageUrl,
  });

  final String name;
  final String description;
  final String priceText;
  final String stockText;
  final int? categoryId;
  final String imageUrl;
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({this.product});

  final Product? product;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _imageController;

  int? _categoryId;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(2) : '',
    );
    _stockController =
        TextEditingController(text: product != null ? '${product.stock}' : '');
    _imageController = TextEditingController(text: product?.imageUrl ?? '');
    _categoryId = product?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  void _createCategory() async {
    final app = NovaStoreScope.of(context);
    final controller = TextEditingController();

    final newCategoryName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(app.text('createCategory')),
          content: TextField(
            controller: controller,
            decoration:
                InputDecoration(labelText: app.text('categoryNameLabel')),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(app.text('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(app.text('save')),
            ),
          ],
        );
      },
    );

    if (!mounted || newCategoryName == null) {
      return;
    }

    final errorKey = app.addCategory(newCategoryName);
    if (errorKey != null) {
      setState(() {
        _localError = app.text(errorKey);
      });
      return;
    }

    final matched = app.categories.entries
        .where((entry) =>
            entry.value.toLowerCase() == newCategoryName.toLowerCase())
        .toList();

    if (matched.isNotEmpty) {
      setState(() {
        _categoryId = matched.first.key;
        _localError = null;
      });
    }
  }

  void _submit() {
    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _localError = NovaStoreScope.of(context).text('productNameRequired');
      });
      return;
    }

    Navigator.pop(
      context,
      _ProductFormResult(
        name: _nameController.text,
        description: _descriptionController.text,
        priceText: _priceController.text,
        stockText: _stockController.text,
        categoryId: _categoryId,
        imageUrl: _imageController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);
    final categories = app.categories.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.product == null
                    ? app.text('addProduct')
                    : app.text('editProduct'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Urun Adi'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Aciklama'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Fiyat'),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Stok'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _categoryId,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: categories
                          .map(
                            (entry) => DropdownMenuItem<int>(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        setState(() {
                          _categoryId = value;
                        });
                      },
                    ),
                  ),
                  IconButton(
                    onPressed: _createCategory,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: 'Gorsel URL'),
              ),
              if (_localError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _localError!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(app.text('cancel')),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                      onPressed: _submit, child: Text(app.text('save'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
