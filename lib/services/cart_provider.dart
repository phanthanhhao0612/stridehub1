import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../core/constants/app_constants.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<CartItem> _items = [];
  String? _userId;
  
  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  
  double get totalAmount {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  void setUserId(String? userId) {
    _userId = userId;
    if (userId != null) {
      loadCartFromFirebase();
    } else {
      loadCartFromStorage();
    }
  }

  Future<void> loadCartFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(AppConstants.cartItemsKey);
      
      if (cartJson != null) {
        final List<dynamic> cartList = json.decode(cartJson);
        _items = cartList.map((item) => CartItem.fromMap(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart from storage: $e');
    }
  }

  Future<void> loadCartFromFirebase() async {
    if (_userId == null) return;
    
    try {
      final doc = await _firestore
          .collection('user_carts')
          .doc(_userId)
          .get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final List<dynamic> cartList = data['items'] ?? [];
        _items = cartList.map((item) => CartItem.fromMap(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart from Firebase: $e');
      // Fallback to local storage
      await loadCartFromStorage();
    }
  }

  Future<void> _saveCartToFirebase() async {
    if (_userId == null) {
      await _saveCartToStorage();
      return;
    }
    
    try {
      await _firestore
          .collection('user_carts')
          .doc(_userId)
          .set({
        'items': _items.map((item) => item.toMap()).toList(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Error saving cart to Firebase: $e');
      // Fallback to local storage
      await _saveCartToStorage();
    }
  }

  Future<void> _saveCartToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = json.encode(_items.map((item) => item.toMap()).toList());
      await prefs.setString(AppConstants.cartItemsKey, cartJson);
    } catch (e) {
      debugPrint('Error saving cart to storage: $e');
    }
  }

  void addItem(CartItem newItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.uniqueKey == newItem.uniqueKey,
    );

    if (existingIndex >= 0) {
      // Update quantity if item already exists
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + newItem.quantity,
      );
    } else {
      // Add new item
      _items.add(newItem);
    }

    notifyListeners();
    _saveCartToFirebase();
  }

  void removeItem(String uniqueKey) {
    _items.removeWhere((item) => item.uniqueKey == uniqueKey);
    notifyListeners();
    _saveCartToFirebase();
  }

  void updateItemQuantity(String uniqueKey, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(uniqueKey);
      return;
    }

    final index = _items.indexWhere((item) => item.uniqueKey == uniqueKey);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: newQuantity);
      notifyListeners();
      _saveCartToFirebase();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCartToFirebase();
  }

  bool isInCart(String productId, String color, double size) {
    final uniqueKey = '${productId}_${color}_$size';
    return _items.any((item) => item.uniqueKey == uniqueKey);
  }

  CartItem? getCartItem(String productId, String color, double size) {
    final uniqueKey = '${productId}_${color}_$size';
    try {
      return _items.firstWhere((item) => item.uniqueKey == uniqueKey);
    } catch (e) {
      return null;
    }
  }

  int getItemQuantity(String productId, String color, double size) {
    final item = getCartItem(productId, color, size);
    return item?.quantity ?? 0;
  }

  // Get total quantity of all items
  int get totalQuantity {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  // Check if cart is empty
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
}