import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../models/order.dart' as app_order;
import '../models/user.dart';
import '../core/constants/app_constants.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Products CRUD Operations
  Future<List<Product>> getProducts({int? limit}) async {
    try {
      // Simplified query to avoid composite index requirement
      Query query = _firestore
          .collection(AppConstants.productsCollection)
          .where('isActive', isEqualTo: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final QuerySnapshot snapshot = await query.get();
      
      // Sort in memory instead of Firestore to avoid index requirement
      final products = snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
      products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return products;
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách sản phẩm: $e');
    }
  }

  Future<Product?> getProductById(String productId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .get();

      if (doc.exists) {
        return Product.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin sản phẩm: $e');
    }
  }

  Future<List<Product>> searchProducts(String searchTerm) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.productsCollection)
          .where('isActive', isEqualTo: true)
          .where('name', isGreaterThanOrEqualTo: searchTerm)
          .where('name', isLessThanOrEqualTo: '$searchTerm\uf8ff')
          .get();

      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm sản phẩm: $e');
    }
  }

  Future<List<Product>> getProductsByCategory(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.productsCollection)
          .where('categoryId', isEqualTo: categoryId)
          .where('isActive', isEqualTo: true)
          .get();

      // Sort in memory to avoid index requirement
      final products = snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();  
      products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return products;
    } catch (e) {
      throw Exception('Lỗi khi lấy sản phẩm theo danh mục: $e');
    }
  }

  Future<String> addProduct(Product product) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.productsCollection)
          .add(product.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm sản phẩm: $e');
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .doc(product.id)
          .update(product.toFirestore());
    } catch (e) {
      throw Exception('Lỗi khi cập nhật sản phẩm: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Lỗi khi xóa sản phẩm: $e');
    }
  }

  // Categories CRUD Operations
  Future<List<Category>> getCategories() async {
    try {
      // Simplified query to avoid composite index requirement
      final snapshot = await _firestore
          .collection(AppConstants.categoriesCollection)
          .where('isActive', isEqualTo: true)
          .get();

      // Sort in memory instead of Firestore to avoid index requirement
      final categories = snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
      categories.sort((a, b) => a.name.compareTo(b.name));
      
      return categories;
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách danh mục: $e');
    }
  }

  Future<String> addCategory(Category category) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.categoriesCollection)
          .add(category.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm danh mục: $e');
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _firestore
          .collection(AppConstants.categoriesCollection)
          .doc(category.id)
          .update(category.toFirestore());
    } catch (e) {
      throw Exception('Lỗi khi cập nhật danh mục: $e');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Lỗi khi xóa danh mục: $e');
    }
  }

  // Orders Operations
  Future<String> createOrder(app_order.Order order) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.ordersCollection)
          .add(order.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi tạo đơn hàng: $e');
    }
  }

  Future<List<app_order.Order>> getOrdersByUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.ordersCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => app_order.Order.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách đơn hàng: $e');
    }
  }

  Future<List<app_order.Order>> getAllOrders({int? limit}) async {
    try {
      Query query = _firestore
          .collection(AppConstants.ordersCollection)
          .orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => app_order.Order.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy tất cả đơn hàng: $e');
    }
  }

  Future<void> updateOrderStatus(String orderId, app_order.OrderStatus status) async {
    try {
      await _firestore
          .collection(AppConstants.ordersCollection)
          .doc(orderId)
          .update({
        'status': status.name,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái đơn hàng: $e');
    }
  }

  // Users Operations
  Future<List<AppUser>> getAllUsers() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách người dùng: $e');
    }
  }

  Future<void> updateUserStatus(String userId, bool isActive) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'isActive': isActive,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái người dùng: $e');
    }
  }

  // Wishlist Operations
  Future<void> addToWishlist(String userId, String productId) async {
    try {
      await _firestore
          .collection(AppConstants.wishlistCollection)
          .doc('${userId}_$productId')
          .set({
        'userId': userId,
        'productId': productId,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi thêm vào danh sách yêu thích: $e');
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    try {
      await _firestore
          .collection(AppConstants.wishlistCollection)
          .doc('${userId}_$productId')
          .delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa khỏi danh sách yêu thích: $e');
    }
  }

  Future<List<String>> getUserWishlist(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.wishlistCollection)
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.map((doc) => doc.data()['productId'] as String).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách yêu thích: $e');
    }
  }
}