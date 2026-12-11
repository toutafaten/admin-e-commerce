import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _currentPage = 0;
  int _totalProducts = 0;
  final int _pageSize = 20;

  // ===========================================================================
  // GETTERS
  // ===========================================================================

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  int get totalProducts => _totalProducts;
  int get loadedProducts => _products.length;
  int get currentPage => _currentPage;

  int get availableProducts => _products.where((p) => p.quantity > 0).length;

  double get totalStockValue {
    return _products.fold(
        0.0, (sum, product) => sum + (product.price * product.quantity));
  }

  List<ProductModel> get outOfStockProducts {
    return _products.where((product) => product.quantity == 0).toList();
  }

  List<ProductModel> get lowStockProducts {
    return _products
        .where((product) => product.quantity > 0 && product.quantity < 10)
        .toList();
  }

  // ===========================================================================
  // ✅ FETCH PRODUCTS (AVEC PAGINATION)
  // ===========================================================================

  Future<void> fetchProducts({bool refresh = false}) async {
    if (refresh) {
      _products.clear();
      _currentPage = 0;
      _hasMore = true;
      _totalProducts = 0;
    }

    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Fetching products - Page: $_currentPage');

      final response = await ApiService.getProducts(
        page: _currentPage,
        limit: _pageSize,
      );

      if (response['success']) {
        final data = response['data'];

        final List<dynamic> productsData = data['products'] ?? [];

        if (data['pagination'] != null) {
          final pagination = data['pagination'];
          _totalProducts = pagination['total'] ?? 0;
          _hasMore = pagination['hasMore'] ?? false;
        } else {
          _totalProducts = data['total'] ?? 0;
          _hasMore = data['hasMore'] ?? false;
        }

        final newProducts = productsData.map((productJson) {
          return ProductModel.fromJson(productJson);
        }).toList();

        if (refresh) {
          _products = newProducts;
        } else {
          _products.addAll(newProducts);
        }

        _currentPage++;

        debugPrint('✅ Loaded ${newProducts.length} products');
        debugPrint(
            '📊 Total: $_totalProducts, Loaded: ${_products.length}, HasMore: $_hasMore');
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors de la récupération';
        debugPrint('❌ Error: $_error');
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      debugPrint('❌ Exception: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // ✅ LOAD MORE (LAZY LOADING)
  // ===========================================================================

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      debugPrint('🔄 Loading more products - Page: $_currentPage');

      final response = await ApiService.getProducts(
        page: _currentPage,
        limit: _pageSize,
      );

      if (response['success']) {
        final data = response['data'];
        final List<dynamic> productsData = data['products'] ?? [];

        if (data['pagination'] != null) {
          _hasMore = data['pagination']['hasMore'] ?? false;
        } else {
          _hasMore = data['hasMore'] ?? false;
        }

        final newProducts = productsData.map((productJson) {
          return ProductModel.fromJson(productJson);
        }).toList();

        _products.addAll(newProducts);
        _currentPage++;

        debugPrint('✅ Loaded ${newProducts.length} more products');
        debugPrint('📊 Total loaded: ${_products.length}/$_totalProducts');
      }
    } catch (e) {
      debugPrint('❌ Error loading more: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // ✅ ADD PRODUCT
  // ===========================================================================

  Future<bool> addProduct(ProductModel product) async {
    try {
      debugPrint('📝 Adding product: ${product.nameAr}');
      debugPrint('📸 Images: ${product.images}');

      final response = await ApiService.createProduct(product.toMap());

      if (response['success']) {
        await fetchProducts(refresh: true);
        debugPrint('✅ Product added successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to add product: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de l\'ajout: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // ===========================================================================
  // ✅ UPDATE PRODUCT
  // ===========================================================================

  Future<bool> updateProduct(ProductModel product) async {
    try {
      if (product.id == null || product.id!.isEmpty) {
        debugPrint('❌ Product ID is null or empty');
        return false;
      }

      debugPrint('📝 Updating product: ${product.id}');
      debugPrint('📸 Images: ${product.images}');

      final response =
      await ApiService.updateProduct(product.id!, product.toMap());

      if (response['success']) {
        final index = _products.indexWhere((p) => p.id == product.id);
        if (index != -1) {
          _products[index] = product;
        }
        debugPrint('✅ Product updated successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to update product: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la mise à jour: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // ===========================================================================
  // ✅ DELETE PRODUCT — CORRIGÉ
  // ===========================================================================

  Future<bool> deleteProduct(String productId) async {
    try {
      if (productId.isEmpty) {
        debugPrint('❌ Product ID is empty');
        return false;
      }

      debugPrint('🗑️ Deleting product: $productId');

      // ✅ FIX 1: Timeout explicite pour ne jamais bloquer indéfiniment
      final response = await ApiService.deleteProduct(productId)
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint('⏰ Delete timeout for product: $productId');
          return {'success': false, 'message': 'Timeout - serveur trop lent'};
        },
      );

      debugPrint('🗑️ Delete response: $response');

      if (response['success']) {
        // ✅ FIX 2: Retirer le produit localement immédiatement
        _products.removeWhere((product) => product.id == productId);
        _totalProducts = _totalProducts > 0 ? _totalProducts - 1 : 0;
        debugPrint('✅ Product deleted successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to delete product: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la suppression: $e';
      debugPrint('❌ Exception during delete: $_error');
      notifyListeners();
      return false;
    }
  }

  // ===========================================================================
  // ✅ UPDATE PRODUCT QUANTITY
  // ===========================================================================

  Future<bool> updateProductQuantity(String productId, int newQuantity) async {
    try {
      if (productId.isEmpty) {
        debugPrint('❌ Product ID is empty');
        return false;
      }

      final index = _products.indexWhere((p) => p.id == productId);
      if (index == -1) {
        debugPrint('❌ Product not found');
        return false;
      }

      final product = _products[index];
      final updatedProduct = product.copyWith(quantity: newQuantity);

      return await updateProduct(updatedProduct);
    } catch (e) {
      _error = 'Erreur lors de la mise à jour de la quantité: $e';
      debugPrint('❌ Exception: $_error');
      return false;
    }
  }

  // ===========================================================================
  // 🔍 SEARCH PRODUCTS
  // ===========================================================================

  List<ProductModel> searchProducts(String query, bool isArabic) {
    if (query.isEmpty) return _products;

    return _products.where((product) {
      final name = product.getName(isArabic).toLowerCase();
      final description = product.getDescription(isArabic).toLowerCase();
      final price = product.price.toString();

      return name.contains(query.toLowerCase()) ||
          description.contains(query.toLowerCase()) ||
          price.contains(query.toLowerCase());
    }).toList();
  }

  // ===========================================================================
  // 🔄 FORCE REFRESH
  // ===========================================================================

  Future<void> forceRefresh() async {
    await fetchProducts(refresh: true);
  }

  // ===========================================================================
  // ❌ CLEAR ERROR
  // ===========================================================================

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ===========================================================================
  // 🔍 GET PRODUCT BY ID
  // ===========================================================================

  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // ===========================================================================
  // ✅ CHECK IF PRODUCT EXISTS
  // ===========================================================================

  bool productExists(String id) {
    return _products.any((product) => product.id == id);
  }

  // ===========================================================================
  // 📊 GET STATISTICS
  // ===========================================================================

  Map<String, dynamic> getStatistics() {
    return {
      'total': totalProducts,
      'loaded': loadedProducts,
      'inStock': availableProducts,
      'outOfStock': outOfStockProducts.length,
      'lowStock': lowStockProducts.length,
      'totalValue': totalStockValue,
      'hasMore': hasMore,
      'currentPage': currentPage,
    };
  }

  Map<String, dynamic> getStats() {
    return getStatistics();
  }

  // ===========================================================================
  // 📈 GET LOAD PROGRESS
  // ===========================================================================

  double getLoadProgress() {
    if (_totalProducts == 0) return 0.0;
    return _products.length / _totalProducts;
  }

  // ===========================================================================
  // 🔢 GET TOTAL PAGES
  // ===========================================================================

  int getTotalPages() {
    return (_totalProducts / _pageSize).ceil();
  }

  // ===========================================================================
  // 📋 FILTER PRODUCTS
  // ===========================================================================

  List<ProductModel> filterProducts({
    bool? inStock,
    double? minPrice,
    double? maxPrice,
  }) {
    return _products.where((product) {
      if (inStock != null && product.isInStock() != inStock) return false;
      if (minPrice != null && product.price < minPrice) return false;
      if (maxPrice != null && product.price > maxPrice) return false;
      return true;
    }).toList();
  }

  // ===========================================================================
  // 🐛 DEBUG PRODUCT IDS
  // ===========================================================================

  void debugProductIds() {
    debugPrint('=== Product IDs Debug ===');
    for (int i = 0; i < _products.length; i++) {
      debugPrint(
          'Product $i: ID = ${_products[i].id}, Name = ${_products[i].nameAr}');
      debugPrint('  Images: ${_products[i].images}');
    }
    debugPrint('Total products: ${_products.length}');
    debugPrint('========================');
  }

  // ===========================================================================
  // 🔄 RESET
  // ===========================================================================

  void reset() {
    _products.clear();
    _currentPage = 0;
    _hasMore = true;
    _totalProducts = 0;
    _error = null;
    _isLoading = false;
    _isLoadingMore = false;
    notifyListeners();
  }

  // ===========================================================================
  // ⏰ SHOULD REFRESH (Cache management)
  // ===========================================================================

  DateTime? _lastFetch;

  bool shouldRefresh() {
    if (_lastFetch == null) return true;
    final difference = DateTime.now().difference(_lastFetch!);
    return difference.inMinutes > 5;
  }

  void _updateLastFetch() {
    _lastFetch = DateTime.now();
  }
}