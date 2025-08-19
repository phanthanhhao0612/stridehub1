import 'package:flutter/foundation.dart';
import '../models/category.dart' as app_category;
import '../models/product.dart';
import '../services/firebase_service.dart';
import 'product_provider.dart';

class CategoryProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final ProductProvider? _productProvider;
  
  List<app_category.Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  CategoryProvider({ProductProvider? productProvider}) : _productProvider = productProvider;

  List<app_category.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasCategories => _categories.isNotEmpty;

  Future<void> loadCategories() async {
    _setLoading(true);
    _clearError();

    try {
      _categories = await _firebaseService.getCategories();
      _setLoading(false);
    } catch (e) {
      _setError('Không thể tải danh mục: ${e.toString()}');
      _categories = [];
      _setLoading(false);
    }
  }


  Future<bool> addCategory(app_category.Category category) async {
    _setLoading(true);
    _clearError();

    try {
      // Add to Firebase and get the generated ID
      final categoryId = await _firebaseService.addCategory(category);
      
      // Update category with the generated ID
      final updatedCategory = app_category.Category(
        id: categoryId,
        name: category.name,
        description: category.description,
        isActive: category.isActive,
        createdAt: category.createdAt,
        updatedAt: category.updatedAt,
      );

      // Add to local list with updated ID
      _categories.add(updatedCategory);
      _categories.sort((a, b) => a.name.compareTo(b.name));

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể thêm danh mục: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateCategory(app_category.Category category) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the category to update
      final categoryIndex = _categories.indexWhere((c) => c.id == category.id);
      if (categoryIndex == -1) {
        _setError('Không tìm thấy danh mục');
        _setLoading(false);
        return false;
      }

      // Update in Firebase
      await _firebaseService.updateCategory(category);

      // Update in local list
      _categories[categoryIndex] = category;
      _categories.sort((a, b) => a.name.compareTo(b.name));

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật danh mục: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the category to delete
      final categoryIndex = _categories.indexWhere((category) => category.id == categoryId);
      if (categoryIndex == -1) {
        _setError('Không tìm thấy danh mục');
        _setLoading(false);
        return false;
      }

      // Delete from Firebase
      await _firebaseService.deleteCategory(categoryId);

      // Remove from local list
      _categories.removeAt(categoryIndex);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể xóa danh mục: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  app_category.Category? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  List<app_category.Category> searchCategories(String query) {
    if (query.isEmpty) return _categories;
    
    return _categories.where((category) =>
      category.name.toLowerCase().contains(query.toLowerCase()) ||
      category.description.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  int getProductsCountForCategory(String categoryId) {
    if (_productProvider == null) return 0;
    return _productProvider!.products
        .where((product) => product.categoryId == categoryId)
        .length;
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

  void clearError() {
    _clearError();
  }
}