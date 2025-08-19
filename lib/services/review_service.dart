import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_review.dart';
import '../models/order.dart' as app_order;

class ReviewService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<ProductReview> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProductReview> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Add a new review for a product
  Future<bool> addReview({
    required String productId,
    required String userId,
    required String userName,
    required String userEmail,
    required int rating,
    required String comment,
    String? orderId,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      // Check if user already reviewed this product
      final existingReview = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .where('userId', isEqualTo: userId)
          .get();

      if (existingReview.docs.isNotEmpty) {
        _setError('Bạn đã đánh giá sản phẩm này rồi');
        _setLoading(false);
        return false;
      }

      // Verify purchase if orderId is provided
      bool isVerifiedPurchase = false;
      if (orderId != null) {
        final orderDoc = await _firestore
            .collection('orders')
            .doc(orderId)
            .get();
        
        if (orderDoc.exists) {
          final orderData = orderDoc.data()!;
          final order = app_order.Order.fromMap({...orderData, 'id': orderDoc.id});
          
          // Check if order belongs to user and contains the product
          if (order.userId == userId && 
              order.status == app_order.OrderStatus.delivered &&
              order.items.any((item) => item.productId == productId)) {
            isVerifiedPurchase = true;
          }
        }
      }

      final review = ProductReview(
        id: '',
        productId: productId,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isVerifiedPurchase: isVerifiedPurchase,
        orderId: orderId,
      );

      final docRef = await _firestore
          .collection('reviews')
          .add(review.toFirestore());

      // Add to local list
      final newReview = review.copyWith(id: docRef.id);
      _reviews.insert(0, newReview);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể thêm đánh giá: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Get reviews for a specific product
  Future<List<ProductReview>> getProductReviews(String productId) async {
    try {
      // First get all reviews for the product without ordering
      final querySnapshot = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .get();

      final reviews = querySnapshot.docs
          .map((doc) => ProductReview.fromFirestore(doc))
          .toList();
      
      // Sort in memory to avoid composite index requirement
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return reviews;
    } catch (e) {
      debugPrint('Error loading product reviews: $e');
      return [];
    }
  }

  /// Get rating summary for a product
  Future<ProductRatingSummary> getProductRatingSummary(String productId) async {
    try {
      final reviews = await getProductReviews(productId);
      return ProductRatingSummary.fromReviews(reviews);
    } catch (e) {
      debugPrint('Error loading rating summary: $e');
      return ProductRatingSummary.empty();
    }
  }

  /// Load reviews for current user
  Future<void> loadUserReviews(String userId) async {
    _setLoading(true);
    _setError(null);

    try {
      final querySnapshot = await _firestore
          .collection('reviews')
          .where('userId', isEqualTo: userId)
          .get();

      final reviews = querySnapshot.docs
          .map((doc) => ProductReview.fromFirestore(doc))
          .toList();
      
      // Sort in memory to avoid composite index requirement
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _reviews = reviews;

      _setLoading(false);
    } catch (e) {
      _setError('Không thể tải danh sách đánh giá: ${e.toString()}');
      _setLoading(false);
    }
  }

  /// Update an existing review
  Future<bool> updateReview({
    required String reviewId,
    required int rating,
    required String comment,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await _firestore
          .collection('reviews')
          .doc(reviewId)
          .update({
        'rating': rating,
        'comment': comment,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update local list
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index != -1) {
        _reviews[index] = _reviews[index].copyWith(
          rating: rating,
          comment: comment,
          updatedAt: DateTime.now(),
        );
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật đánh giá: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Delete a review
  Future<bool> deleteReview(String reviewId) async {
    _setLoading(true);
    _setError(null);

    try {
      await _firestore
          .collection('reviews')
          .doc(reviewId)
          .delete();

      // Remove from local list
      _reviews.removeWhere((r) => r.id == reviewId);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể xóa đánh giá: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Check if user can review a product (has purchased and not reviewed yet)
  Future<Map<String, dynamic>> canUserReview(String userId, String productId) async {
    try {
      // Check if already reviewed
      final existingReview = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .where('userId', isEqualTo: userId)
          .get();

      if (existingReview.docs.isNotEmpty) {
        return {
          'canReview': false,
          'reason': 'already_reviewed',
          'message': 'Bạn đã đánh giá sản phẩm này rồi',
        };
      }

      // Check if user has purchased this product
      // Use simple query first, then filter in memory to avoid composite index
      final ordersSnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();

      String? purchaseOrderId;
      for (final orderDoc in ordersSnapshot.docs) {
        final orderData = orderDoc.data();
        final order = app_order.Order.fromMap({...orderData, 'id': orderDoc.id});
        
        // Filter by delivered status in memory and check if contains product
        if (order.status == app_order.OrderStatus.delivered &&
            order.items.any((item) => item.productId == productId)) {
          purchaseOrderId = order.id;
          break;
        }
      }

      if (purchaseOrderId != null) {
        return {
          'canReview': true,
          'orderId': purchaseOrderId,
          'verified': true,
        };
      }

      // Allow review even without purchase but not verified
      return {
        'canReview': true,
        'verified': false,
      };
    } catch (e) {
      return {
        'canReview': false,
        'reason': 'error',
        'message': 'Lỗi khi kiểm tra quyền đánh giá',
      };
    }
  }

  /// Get all reviews (for admin)
  Future<void> loadAllReviews() async {
    _setLoading(true);
    _setError(null);

    try {
      final querySnapshot = await _firestore
          .collection('reviews')
          .get();

      final reviews = querySnapshot.docs
          .map((doc) => ProductReview.fromFirestore(doc))
          .toList();
      
      // Sort in memory to avoid composite index requirement
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _reviews = reviews;

      _setLoading(false);
    } catch (e) {
      _setError('Không thể tải danh sách đánh giá: ${e.toString()}');
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}