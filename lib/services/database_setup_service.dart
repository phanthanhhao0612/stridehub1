import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/category.dart' as app_category;
import '../models/product.dart';
import '../models/order.dart' as app_order;
import '../core/constants/app_constants.dart';

/// Service for setting up the Firestore database structure
class DatabaseSetupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize the database with demo data and structure
  Future<void> initializeDatabase() async {
    try {
      debugPrint('Starting database initialization...');
      
      await _createCollections();
      await _setupDemoUsers();
      await _setupDemoCategories();
      await _setupDemoProducts();
      await _setupDemoOrders();
      await _setupAdminRoles();
      
      debugPrint('Database initialization completed successfully');
    } catch (e) {
      debugPrint('Database initialization failed: $e');
      rethrow;
    }
  }

  /// Create all necessary collections with indexes
  Future<void> _createCollections() async {
    debugPrint('Creating collections...');
    
    // Create collection documents to ensure collections exist
    final collections = [
      AppConstants.usersCollection,
      AppConstants.productsCollection,
      AppConstants.categoriesCollection,
      AppConstants.ordersCollection,
      AppConstants.wishlistCollection,
      'admin_roles',
      'admin_activity',
      'notifications',
      'app_settings',
    ];

    for (final collection in collections) {
      try {
        // Create a temporary document to ensure collection exists
        final docRef = _firestore.collection(collection).doc('_temp');
        await docRef.set({'created': FieldValue.serverTimestamp()});
        await docRef.delete();
        debugPrint('Created collection: $collection');
      } catch (e) {
        debugPrint('Error creating collection $collection: $e');
      }
    }
  }

  /// Setup demo users
  Future<void> _setupDemoUsers() async {
    debugPrint('Setting up demo users...');
    
    final now = DateTime.now();
    final users = [
      AppUser(
        id: 'admin_demo_1',
        email: 'admin@stridehub.com',
        fullName: 'Admin Demo',
        phone: '0900000000',
        role: UserRole.admin,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 365)),
        updatedAt: now,
      ),
      AppUser(
        id: 'client_demo_1',
        email: 'user1@gmail.com',
        fullName: 'Nguyễn Văn A',
        phone: '0901234567',
        address: '123 Đường Lê Lợi, Quận 1, TP.HCM',
        role: UserRole.client,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      AppUser(
        id: 'client_demo_2',
        email: 'user2@gmail.com',
        fullName: 'Trần Thị B',
        phone: '0987654321',
        address: '456 Đường Nguyễn Huệ, Quận 3, TP.HCM',
        role: UserRole.client,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    for (final user in users) {
      try {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.id)
            .set(user.toFirestore());
        debugPrint('Created user: ${user.email}');
      } catch (e) {
        debugPrint('Error creating user ${user.email}: $e');
      }
    }
  }

  /// Setup demo categories
  Future<void> _setupDemoCategories() async {
    debugPrint('Setting up demo categories...');
    
    final now = DateTime.now();
    final categories = [
      app_category.Category(
        id: 'cat_sports',
        name: 'Giày thể thao',
        description: 'Giày dành cho thể thao và hoạt động vận động',
        isActive: true,
        createdAt: now.subtract(const Duration(days: 100)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      app_category.Category(
        id: 'cat_sneakers',
        name: 'Giày sneaker',
        description: 'Giày thời trang phong cách đường phố',
        isActive: true,
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now.subtract(const Duration(days: 8)),
      ),
      app_category.Category(
        id: 'cat_heels',
        name: 'Giày cao gót',
        description: 'Giày cao gót thời trang cho nữ',
        isActive: true,
        createdAt: now.subtract(const Duration(days: 80)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      app_category.Category(
        id: 'cat_boots',
        name: 'Giày boots',
        description: 'Giày bốt cao cổ phong cách',
        isActive: true,
        createdAt: now.subtract(const Duration(days: 70)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    for (final category in categories) {
      try {
        await _firestore
            .collection(AppConstants.categoriesCollection)
            .doc(category.id)
            .set(category.toFirestore());
        debugPrint('Created category: ${category.name}');
      } catch (e) {
        debugPrint('Error creating category ${category.name}: $e');
      }
    }
  }

  /// Setup demo products
  Future<void> _setupDemoProducts() async {
    debugPrint('Setting up demo products...');
    
    final now = DateTime.now();
    final products = [
      Product(
        id: 'prod_nike_air_max',
        name: 'Nike Air Max 270',
        description: 'Giày thể thao Nike Air Max 270 với thiết kế hiện đại và công nghệ đệm khí tiên tiến.',
        price: 2890000,
        categoryId: 'cat_sports',
        brand: 'Nike',
        colors: ['Trắng', 'Đen', 'Xám'],
        sizes: [38, 39, 40, 41, 42, 43],
        imageUrls: [
          'https://static.nike.com/a/images/t_PDP_1728_v1/f_auto,q_auto:eco/skystalker-air-max-270-shoes-KkLcGR.png',
        ],
        stockQuantity: 50,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Product(
        id: 'prod_adidas_ultraboost',
        name: 'Adidas Ultraboost 22',
        description: 'Giày chạy bộ Adidas Ultraboost 22 với công nghệ Boost và thiết kế thoáng khí.',
        price: 3200000,
        categoryId: 'cat_sports',
        brand: 'Adidas',
        colors: ['Trắng', 'Đen', 'Xanh dương'],
        sizes: [37, 38, 39, 40, 41, 42, 43, 44],
        imageUrls: [
          'https://assets.adidas.com/images/h_840,f_auto,q_auto,fl_lossy,c_fill,g_auto/fbaf991a78bc4896a3e9ad7800abcec6_9366/Ultraboost_22_Shoes_Black_GZ0127_01_standard.jpg',
        ],
        stockQuantity: 35,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      Product(
        id: 'prod_converse_chuck',
        name: 'Converse Chuck Taylor',
        description: 'Giày sneaker classic Converse Chuck Taylor All Star với thiết kế timeless.',
        price: 1590000,
        categoryId: 'cat_sneakers',
        brand: 'Converse',
        colors: ['Trắng', 'Đen', 'Đỏ', 'Hồng'],
        sizes: [36, 37, 38, 39, 40, 41, 42],
        imageUrls: [
          'https://www.converse.com/dw/image/v2/BCZC_PRD/on/demandware.static/-/Sites-cnv-master-catalog/default/dw2f8bb3fa/images/a_107/M7650_A_107X1.jpg',
        ],
        stockQuantity: 25,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Product(
        id: 'prod_vans_old_skool',
        name: 'Vans Old Skool',
        description: 'Giày sneaker Vans Old Skool với thiết kế skate classic và độ bền cao.',
        price: 1890000,
        categoryId: 'cat_sneakers',
        brand: 'Vans',
        colors: ['Đen trắng', 'Navy', 'Xám'],
        sizes: [37, 38, 39, 40, 41, 42, 43],
        imageUrls: [
          'https://images.vans.com/is/image/Vans/D3HY28-HERO?\$583x583\$',
        ],
        stockQuantity: 40,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    for (final product in products) {
      try {
        await _firestore
            .collection(AppConstants.productsCollection)
            .doc(product.id)
            .set(product.toFirestore());
        debugPrint('Created product: ${product.name}');
      } catch (e) {
        debugPrint('Error creating product ${product.name}: $e');
      }
    }
  }

  /// Setup demo orders
  Future<void> _setupDemoOrders() async {
    debugPrint('Setting up demo orders...');
    
    final now = DateTime.now();
    final orders = [
      app_order.Order(
        id: 'order_demo_1',
        userId: 'client_demo_1',
        items: [
          app_order.OrderItem(
            productId: 'prod_nike_air_max',
            productName: 'Nike Air Max 270',
            productImage: 'https://static.nike.com/a/images/t_PDP_1728_v1/f_auto,q_auto:eco/skystalker-air-max-270-shoes-KkLcGR.png',
            price: 2890000,
            quantity: 1,
            color: 'Trắng',
            size: 42,
          ),
        ],
        status: app_order.OrderStatus.delivered,
        subtotal: 2890000,
        shippingFee: 30000,
        total: 2920000,
        customerName: 'Nguyễn Văn A',
        customerPhone: '0901234567',
        customerEmail: 'user1@gmail.com',
        deliveryAddress: '123 Đường Lê Lợi, Quận 1, TP.HCM',
        notes: '',
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      app_order.Order(
        id: 'order_demo_2',
        userId: 'client_demo_2',
        items: [
          app_order.OrderItem(
            productId: 'prod_converse_chuck',
            productName: 'Converse Chuck Taylor',
            productImage: 'https://www.converse.com/dw/image/v2/BCZC_PRD/on/demandware.static/-/Sites-cnv-master-catalog/default/dw2f8bb3fa/images/a_107/M7650_A_107X1.jpg',
            price: 1590000,
            quantity: 2,
            color: 'Đen',
            size: 38,
          ),
        ],
        status: app_order.OrderStatus.pending,
        subtotal: 3180000,
        shippingFee: 30000,
        total: 3210000,
        customerName: 'Trần Thị B',
        customerPhone: '0987654321',
        customerEmail: 'user2@gmail.com',
        deliveryAddress: '456 Đường Nguyễn Huệ, Quận 3, TP.HCM',
        notes: 'Giao hàng buổi chiều',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    for (final order in orders) {
      try {
        await _firestore
            .collection(AppConstants.ordersCollection)
            .doc(order.id)
            .set(order.toFirestore());
        debugPrint('Created order: ${order.id}');
      } catch (e) {
        debugPrint('Error creating order ${order.id}: $e');
      }
    }
  }

  /// Setup admin roles
  Future<void> _setupAdminRoles() async {
    debugPrint('Setting up admin roles...');
    
    final now = DateTime.now();
    try {
      // Grant admin role to demo admin
      await _firestore.collection('admin_roles').doc('admin_demo_1').set({
        'userId': 'admin_demo_1',
        'isActive': true,
        'grantedAt': Timestamp.fromDate(now.subtract(const Duration(days: 365))),
        'grantedBy': 'system',
        'expiresAt': null,
        'permissions': {
          'manage_products': true,
          'manage_categories': true,
          'manage_orders': true,
          'manage_users': true,
          'view_analytics': true,
          'manage_notifications': true,
          'manage_admins': true,
        },
        'updatedAt': Timestamp.fromDate(now),
      });
      debugPrint('Created admin role for demo admin');
    } catch (e) {
      debugPrint('Error creating admin role: $e');
    }
  }

  /// Setup app settings
  Future<void> setupAppSettings() async {
    debugPrint('Setting up app settings...');
    
    try {
      await _firestore.collection('app_settings').doc('general').set({
        'app_name': 'StrideHub',
        'app_version': '1.0.0',
        'maintenance_mode': false,
        'allow_registration': true,
        'default_shipping_fee': 30000,
        'currency': 'VND',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('app_settings').doc('notifications').set({
        'enable_order_notifications': true,
        'enable_promotion_notifications': true,
        'notification_sound': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('App settings created successfully');
    } catch (e) {
      debugPrint('Error creating app settings: $e');
    }
  }

  /// Check if database is already initialized
  Future<bool> isDatabaseInitialized() async {
    try {
      final usersCount = await _firestore
          .collection(AppConstants.usersCollection)
          .limit(1)
          .get();
      
      return usersCount.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking database status: $e');
      return false;
    }
  }

  /// Clear all demo data (for development purposes)
  Future<void> clearDemoData() async {
    debugPrint('Clearing demo data...');
    
    final collections = [
      AppConstants.usersCollection,
      AppConstants.productsCollection,
      AppConstants.categoriesCollection,
      AppConstants.ordersCollection,
      AppConstants.wishlistCollection,
      'admin_roles',
      'admin_activity',
    ];

    for (final collection in collections) {
      try {
        final snapshot = await _firestore.collection(collection).get();
        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
        debugPrint('Cleared collection: $collection');
      } catch (e) {
        debugPrint('Error clearing collection $collection: $e');
      }
    }
  }
}