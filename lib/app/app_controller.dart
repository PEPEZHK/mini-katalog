import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../models/app_preferences.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/product_repository.dart';

class AuthAttempt {
  const AuthAttempt._({required this.success, this.errorKey});

  final bool success;
  final String? errorKey;

  factory AuthAttempt.ok() => const AuthAttempt._(success: true);

  factory AuthAttempt.fail(String errorKey) {
    return AuthAttempt._(success: false, errorKey: errorKey);
  }
}

enum SortMode { nameAsc, priceAsc, priceDesc, stockAsc, stockDesc }

class NovaStoreController extends ChangeNotifier {
  NovaStoreController();

  static const String adminEmail = 'admin.email@gmail.com';
  static const String adminPassword = 'admin123';

  final ProductRepository _productRepository = ProductRepository();

  bool _isReady = false;
  ThemeMode _themeMode = ThemeMode.system;
  AppLanguage _language = AppLanguage.tr;
  SessionUser? _currentUser;

  List<RegisteredUser> _registeredUsers = const <RegisteredUser>[];
  List<Product> _products = const <Product>[];

  int _cartCount = 0;
  String _profileName = '';
  String _profileCity = '';

  Map<int, String> _categories = {
    1: 'Electronics',
    2: 'Home & Kitchen',
    3: 'Fashion',
    4: 'Books',
    5: 'Sports',
  };

  bool get isReady => _isReady;
  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  SessionUser? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  List<Product> get products => List<Product>.unmodifiable(_products);
  Map<int, String> get categories => Map<int, String>.unmodifiable(_categories);
  int get cartCount => _cartCount;
  String get profileName => _profileName;
  String get profileCity => _profileCity;

  String get roleTextKey => isAdmin ? 'roleAdmin' : 'roleViewer';

  String get effectiveProfileName {
    if (_profileName.trim().isNotEmpty) {
      return _profileName.trim();
    }
    final email = _currentUser?.email ?? '';
    if (email.isEmpty) {
      return '';
    }
    return email.split('@').first;
  }

  Future<void> initialize() async {
    _products = await _productRepository.loadProducts();
    _isReady = true;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    _language = language;
    notifyListeners();
  }

  Future<AuthAttempt> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || password.isEmpty) {
      return AuthAttempt.fail('loginValidation');
    }

    if (normalizedEmail == adminEmail && password == adminPassword) {
      _currentUser = const SessionUser(
        userId: 'admin',
        email: adminEmail,
        role: UserRole.admin,
      );
      _profileName = 'admin.email';
      _profileCity = '';
      _cartCount = 0;
      notifyListeners();
      return AuthAttempt.ok();
    }

    final viewer = _registeredUsers.where(
      (user) => user.email == normalizedEmail && user.password == password,
    );

    if (viewer.isEmpty) {
      return AuthAttempt.fail('loginInvalidCredentials');
    }

    final first = viewer.first;
    _currentUser = SessionUser(
      userId: first.userId,
      email: first.email,
      role: UserRole.viewer,
    );
    _profileName = first.email.split('@').first;
    _profileCity = '';
    _cartCount = 0;
    notifyListeners();

    return AuthAttempt.ok();
  }

  Future<AuthAttempt> signup({
    required String email,
    required String password,
    required String confirmPassword,
    required bool rememberMe,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      return AuthAttempt.fail('signupValidation');
    }
    if (password.length < 6) {
      return AuthAttempt.fail('signupPasswordMin');
    }
    if (password != confirmPassword) {
      return AuthAttempt.fail('signupPasswordMismatch');
    }
    if (normalizedEmail == adminEmail) {
      return AuthAttempt.fail('signupReservedEmail');
    }
    if (_registeredUsers.any((user) => user.email == normalizedEmail)) {
      return AuthAttempt.fail('signupEmailExists');
    }

    final newUser = RegisteredUser(
      userId: 'viewer-${DateTime.now().microsecondsSinceEpoch}',
      email: normalizedEmail,
      password: password,
    );

    _registeredUsers = [..._registeredUsers, newUser];

    _currentUser = SessionUser(
      userId: newUser.userId,
      email: newUser.email,
      role: UserRole.viewer,
    );
    _profileName = normalizedEmail.split('@').first;
    _profileCity = '';
    _cartCount = 0;
    notifyListeners();

    return AuthAttempt.ok();
  }

  void logout() {
    _currentUser = null;
    _profileName = '';
    _profileCity = '';
    _cartCount = 0;
    notifyListeners();
  }

  void addToCart() {
    _cartCount += 1;
    notifyListeners();
  }

  void saveProfile({required String name, required String city}) {
    _profileName = name.trim();
    _profileCity = city.trim();
    notifyListeners();
  }

  String? addCategory(String rawName) {
    if (!isAdmin) {
      return 'viewerReadOnly';
    }

    final name = rawName.trim();
    if (name.isEmpty) {
      return 'categoryNameRequired';
    }

    final alreadyExists = _categories.values.any(
      (value) => value.toLowerCase() == name.toLowerCase(),
    );

    if (alreadyExists) {
      return 'categoryAlreadyExists';
    }

    final nextId =
        _categories.keys.fold<int>(0, (max, id) => id > max ? id : max) + 1;
    _categories = {..._categories, nextId: name};
    notifyListeners();
    return null;
  }

  String? createProduct({
    required String name,
    required String description,
    required String priceText,
    required String stockText,
    required int? categoryId,
    required String imageUrl,
  }) {
    if (!isAdmin) {
      return 'viewerReadOnly';
    }

    final validation = _validateProductInput(
      name: name,
      priceText: priceText,
      stockText: stockText,
      categoryId: categoryId,
    );
    if (validation != null) {
      return validation;
    }

    final nextId =
        _products.fold<int>(0, (max, p) => p.id > max ? p.id : max) + 1;

    final product = Product(
      id: nextId,
      name: name.trim(),
      description: description.trim().isEmpty ? '-' : description.trim(),
      price: double.parse(priceText.trim()),
      stock: int.parse(stockText.trim()),
      categoryId: categoryId!,
      imageUrl: imageUrl.trim().isEmpty
          ? 'https://picsum.photos/seed/novastore_$nextId/400/400'
          : imageUrl.trim(),
    );

    _products = [..._products, product];
    notifyListeners();
    return null;
  }

  String? updateProduct({
    required int productId,
    required String name,
    required String description,
    required String priceText,
    required String stockText,
    required int? categoryId,
    required String imageUrl,
  }) {
    if (!isAdmin) {
      return 'viewerReadOnly';
    }

    final validation = _validateProductInput(
      name: name,
      priceText: priceText,
      stockText: stockText,
      categoryId: categoryId,
    );
    if (validation != null) {
      return validation;
    }

    final index = _products.indexWhere((product) => product.id == productId);
    if (index == -1) {
      return 'productNotFound';
    }

    final updated = Product(
      id: productId,
      name: name.trim(),
      description: description.trim().isEmpty ? '-' : description.trim(),
      price: double.parse(priceText.trim()),
      stock: int.parse(stockText.trim()),
      categoryId: categoryId!,
      imageUrl:
          imageUrl.trim().isEmpty ? _products[index].imageUrl : imageUrl.trim(),
    );

    final copy = [..._products];
    copy[index] = updated;
    _products = copy;
    notifyListeners();
    return null;
  }

  void deleteProduct(int productId) {
    if (!isAdmin) {
      return;
    }

    _products = _products
        .where((product) => product.id != productId)
        .toList(growable: false);
    notifyListeners();
  }

  String? _validateProductInput({
    required String name,
    required String priceText,
    required String stockText,
    required int? categoryId,
  }) {
    if (name.trim().isEmpty) {
      return 'productNameRequired';
    }

    if (categoryId == null || !_categories.containsKey(categoryId)) {
      return 'productCategoryRequired';
    }

    final price = double.tryParse(priceText.trim());
    if (price == null || price <= 0) {
      return 'productPriceInvalid';
    }

    final stock = int.tryParse(stockText.trim());
    if (stock == null || stock < 0) {
      return 'productStockInvalid';
    }

    return null;
  }

  String text(String key, [Map<String, String>? params]) {
    var value = AppStrings.get(_language, key);

    if (params != null) {
      for (final entry in params.entries) {
        value = value.replaceAll('{${entry.key}}', entry.value);
      }
    }

    return value;
  }
}
