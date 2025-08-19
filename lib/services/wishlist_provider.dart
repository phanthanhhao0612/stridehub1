import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../core/constants/app_constants.dart';

class WishlistProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<String> _wishlistProductIds = [];
  String? _userId;
  bool _isLoading = false;

  List<String> get wishlistProductIds => _wishlistProductIds;
  bool get isLoading => _isLoading;
  int get itemCount => _wishlistProductIds.length;
  bool get isEmpty => _wishlistProductIds.isEmpty;
  bool get isNotEmpty => _wishlistProductIds.isNotEmpty;

  void setUserId(String? userId) {
    if (_userId != userId) {
      _userId = userId;
      if (userId != null) {
        loadWishlistFromFirebase();
      } else {
        loadWishlistFromStorage();
      }
    }
  }

  Future<void> loadWishlistFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = prefs.getStringList('wishlist_items') ?? [];
      _wishlistProductIds = wishlistJson;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading wishlist from storage: $e');
    }
  }

  Future<void> loadWishlistFromFirebase() async {
    if (_userId == null) return;
    
    _setLoading(true);
    try {
      _wishlistProductIds = await _firebaseService.getUserWishlist(_userId!);
      _setLoading(false);
    } catch (e) {
      debugPrint('Error loading wishlist from Firebase: $e');
      // Fallback to local storage
      await loadWishlistFromStorage();
      _setLoading(false);
    }
  }

  Future<void> _saveWishlistToFirebase() async {
    if (_userId == null) {
      await _saveWishlistToStorage();
      return;
    }
    
    try {
      // Remove all existing wishlist items for this user
      final existingWishlist = await _firestore
          .collection(AppConstants.wishlistCollection)
          .where('userId', isEqualTo: _userId)
          .get();
      
      // Delete existing items
      final batch = _firestore.batch();
      for (final doc in existingWishlist.docs) {
        batch.delete(doc.reference);
      }
      
      // Add current wishlist items
      for (final productId in _wishlistProductIds) {
        final docRef = _firestore
            .collection(AppConstants.wishlistCollection)
            .doc('${_userId}_$productId');
        batch.set(docRef, {
          'userId': _userId,
          'productId': productId,
          'createdAt': Timestamp.now(),
        });
      }
      
      await batch.commit();
    } catch (e) {
      debugPrint('Error saving wishlist to Firebase: $e');
      // Fallback to local storage
      await _saveWishlistToStorage();
    }
  }

  Future<void> _saveWishlistToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('wishlist_items', _wishlistProductIds);
    } catch (e) {
      debugPrint('Error saving wishlist to storage: $e');
    }
  }

  Future<void> addToWishlist(String productId) async {
    if (!_wishlistProductIds.contains(productId)) {
      _wishlistProductIds.add(productId);
      notifyListeners();
      await _saveWishlistToFirebase();
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    if (_wishlistProductIds.contains(productId)) {
      _wishlistProductIds.remove(productId);
      notifyListeners();
      await _saveWishlistToFirebase();
    }
  }

  Future<void> toggleWishlist(String productId) async {
    if (isInWishlist(productId)) {
      await removeFromWishlist(productId);
    } else {
      await addToWishlist(productId);
    }
  }

  bool isInWishlist(String productId) {
    return _wishlistProductIds.contains(productId);
  }

  Future<void> clearWishlist() async {
    _wishlistProductIds.clear();
    notifyListeners();
    await _saveWishlistToFirebase();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}