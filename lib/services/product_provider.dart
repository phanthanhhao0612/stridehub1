import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/category.dart' as app_category;
import '../services/firebase_service.dart';
import '../screens/client/product_filter_screen.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  List<Product> _products = [];
  List<app_category.Category> _categories = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _currentSearchTerm = '';
  String? _selectedCategoryId;
  ProductFilterCriteria? _currentFilterCriteria;

  // Getters
  List<Product> get products => _products;
  List<app_category.Category> get categories => _categories;
  List<Product> get filteredProducts => _filteredProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get currentSearchTerm => _currentSearchTerm;
  String? get selectedCategoryId => _selectedCategoryId;

  // Initialize default categories in Firebase if none exist
  Future<void> _initializeDefaultData() async {
    try {
      // Check if categories exist
      final categories = await _firebaseService.getCategories();
      if (categories.isEmpty) {
        // Create default categories
        await _createDefaultCategories();
      }
    } catch (e) {
      debugPrint('Error initializing default data: $e');
    }
  }

  Future<void> _createDefaultCategories() async {
    final now = DateTime.now();
    
    final defaultCategories = [
      app_category.Category(
        id: '',
        name: 'Giày thể thao',
        description: 'Giày dành cho thể thao và hoạt động',
        createdAt: now,
        updatedAt: now,
      ),
      app_category.Category(
        id: '',
        name: 'Giày sneaker',
        description: 'Giày thời trang phong cách',
        createdAt: now,
        updatedAt: now,
      ),
      app_category.Category(
        id: '',
        name: 'Giày cao gót',
        description: 'Giày cao gót thời trang',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final category in defaultCategories) {
      try {
        await _firebaseService.addCategory(category);
      } catch (e) {
        debugPrint('Error creating default category: $e');
      }
    }
  }

  Future<void> loadProducts() async {
    _setLoading(true);
    _clearError();

    try {
      // Initialize default data if needed
      await _initializeDefaultData();
      
      // Load products from Firebase
      _products = await _firebaseService.getProducts();
      _filteredProducts = List.from(_products);
      _setLoading(false);
    } catch (e) {
      _setError('Không thể tải danh sách sản phẩm: ${e.toString()}');
      _setLoading(false);
    }
  }

  Future<void> loadCategories() async {
    try {
      // Initialize default data if needed
      await _initializeDefaultData();
      
      // Load categories from Firebase
      _categories = await _firebaseService.getCategories();
      notifyListeners();
    } catch (e) {
      _setError('Không thể tải danh sách danh mục: ${e.toString()}');
    }
  }

  void searchProducts(String searchTerm) {
    _currentSearchTerm = searchTerm;
    _applyFilters();
  }

  void filterByCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      bool matchesSearch = _currentSearchTerm.isEmpty ||
          product.name.toLowerCase().contains(_currentSearchTerm.toLowerCase()) ||
          product.brand.toLowerCase().contains(_currentSearchTerm.toLowerCase());

      bool matchesCategory = _selectedCategoryId == null ||
          product.categoryId == _selectedCategoryId;

      return matchesSearch && matchesCategory;
    }).toList();

    notifyListeners();
  }

  void clearFilters() {
    _currentSearchTerm = '';
    _selectedCategoryId = null;
    _filteredProducts = List.from(_products);
    notifyListeners();
  }

  Product? getProductById(String productId) {
    try {
      return _products.firstWhere((product) => product.id == productId);
    } catch (e) {
      return null;
    }
  }

  app_category.Category? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the product to delete
      final productIndex = _products.indexWhere((product) => product.id == productId);
      if (productIndex == -1) {
        _setError('Không tìm thấy sản phẩm');
        _setLoading(false);
        return false;
      }

      // Delete from Firebase
      await _firebaseService.deleteProduct(productId);

      // Remove from local lists
      _products.removeAt(productIndex);
      _applyFilters(); // Update filtered products

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể xóa sản phẩm: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> addProduct(Product product) async {
    _setLoading(true);
    _clearError();

    try {
      // Add to Firebase and get the generated ID
      final productId = await _firebaseService.addProduct(product);
      
      // Update product with the generated ID
      final updatedProduct = Product(
        id: productId,
        name: product.name,
        description: product.description,
        price: product.price,
        categoryId: product.categoryId,
        brand: product.brand,
        colors: product.colors,
        sizes: product.sizes,
        imageUrls: product.imageUrls,
        stockQuantity: product.stockQuantity,
        createdAt: product.createdAt,
        updatedAt: product.updatedAt,
      );

      // Add to local list with updated ID
      _products.add(updatedProduct);
      _applyFilters(); // Update filtered products

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể thêm sản phẩm: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the product to update
      final productIndex = _products.indexWhere((p) => p.id == product.id);
      if (productIndex == -1) {
        _setError('Không tìm thấy sản phẩm');
        _setLoading(false);
        return false;
      }

      // Update in Firebase
      await _firebaseService.updateProduct(product);

      // Update in local list
      _products[productIndex] = product;
      _applyFilters(); // Update filtered products

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật sản phẩm: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Apply advanced filters with multiple criteria
  void applyAdvancedFilters(ProductFilterCriteria filterCriteria) {
    _currentFilterCriteria = filterCriteria;
    _selectedCategoryId = filterCriteria.categoryId;
    _applyAdvancedFiltering();
  }

  void _applyAdvancedFiltering() {
    if (_currentFilterCriteria == null) {
      _filteredProducts = List.from(_products);
      notifyListeners();
      return;
    }

    final criteria = _currentFilterCriteria!;
    
    _filteredProducts = _products.where((product) {
      // Price filter
      if (product.price < criteria.priceRange.start || 
          product.price > criteria.priceRange.end) {
        return false;
      }

      // Category filter
      if (criteria.categoryId != null && 
          product.categoryId != criteria.categoryId) {
        return false;
      }

      // Brand filter
      if (criteria.brands.isNotEmpty && 
          !criteria.brands.contains(product.brand)) {
        return false;
      }

      // Color filter
      if (criteria.colors.isNotEmpty) {
        bool hasMatchingColor = false;
        for (final color in criteria.colors) {
          if (product.colors.contains(color)) {
            hasMatchingColor = true;
            break;
          }
        }
        if (!hasMatchingColor) return false;
      }

      // Size filter
      if (criteria.sizes.isNotEmpty) {
        bool hasMatchingSize = false;
        for (final size in criteria.sizes) {
          if (product.sizes.contains(size)) {
            hasMatchingSize = true;
            break;
          }
        }
        if (!hasMatchingSize) return false;
      }

      // Search term filter (if still active)
      if (_currentSearchTerm.isNotEmpty) {
        final searchTerm = _currentSearchTerm.toLowerCase();
        if (!product.name.toLowerCase().contains(searchTerm) &&
            !product.brand.toLowerCase().contains(searchTerm) &&
            !product.description.toLowerCase().contains(searchTerm)) {
          return false;
        }
      }

      return true;
    }).toList();

    // Apply sorting
    _applySorting(criteria.sortBy);
    
    notifyListeners();
  }

  void _applySorting(String sortBy) {
    switch (sortBy) {
      case 'name':
        _filteredProducts.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'price_low':
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        _filteredProducts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      default:
        // Default to name sorting
        _filteredProducts.sort((a, b) => a.name.compareTo(b.name));
    }
  }

  /// Clear advanced filters but keep search term
  void clearAdvancedFilters() {
    _currentFilterCriteria = null;
    _selectedCategoryId = null;
    _applyFilters(); // Use the basic filtering
  }

  /// Get filter summary for display
  String getFilterSummary() {
    if (_currentFilterCriteria == null) {
      return _currentSearchTerm.isNotEmpty 
          ? 'Tìm kiếm: "$_currentSearchTerm"'
          : 'Tất cả sản phẩm';
    }

    final criteria = _currentFilterCriteria!;
    final filters = <String>[];

    if (criteria.categoryId != null) {
      final category = getCategoryById(criteria.categoryId!);
      if (category != null) {
        filters.add(category.name);
      }
    }

    if (criteria.brands.isNotEmpty) {
      filters.add('${criteria.brands.length} thương hiệu');
    }

    if (criteria.colors.isNotEmpty) {
      filters.add('${criteria.colors.length} màu');
    }

    if (criteria.sizes.isNotEmpty) {
      filters.add('${criteria.sizes.length} size');
    }

    if (criteria.priceRange.start > 0 || criteria.priceRange.end < 10000000) {
      filters.add('Giá: ${(criteria.priceRange.start / 1000).round()}K-${(criteria.priceRange.end / 1000).round()}K');
    }

    if (_currentSearchTerm.isNotEmpty) {
      filters.add('Tìm: "$_currentSearchTerm"');
    }

    return filters.isEmpty ? 'Tất cả sản phẩm' : filters.join(', ');
  }

  /// Check if any filters are currently active
  bool get hasActiveFilters => 
      _currentFilterCriteria != null || _currentSearchTerm.isNotEmpty;

  /// Get available brands from all products
  List<String> get availableBrands {
    final brands = <String>{};
    for (final product in _products) {
      brands.add(product.brand);
    }
    return brands.toList()..sort();
  }

  /// Get available colors from all products
  List<String> get availableColors {
    final colors = <String>{};
    for (final product in _products) {
      colors.addAll(product.colors);
    }
    return colors.toList()..sort();
  }

  /// Get available sizes from all products
  List<double> get availableSizes {
    final sizes = <double>{};
    for (final product in _products) {
      sizes.addAll(product.sizes);
    }
    return sizes.toList()..sort();
  }

  /// Get price range from all products
  RangeValues get priceRange {
    if (_products.isEmpty) return const RangeValues(0, 10000000);
    
    final prices = _products.map((p) => p.price).toList()..sort();
    return RangeValues(prices.first, prices.last);
  }
}