import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as app_order;
import '../models/cart_item.dart';
import '../models/product.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<app_order.Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;

  List<app_order.Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasOrders => _orders.isNotEmpty;

  void setUserId(String? userId) {
    if (_userId != userId) {
      _userId = userId;
      if (userId != null) {
        loadUserOrders();
      } else {
        _orders.clear();
        notifyListeners();
      }
    }
  }

  Future<String?> placeOrder({
    required List<CartItem> items,
    required String customerName,
    required String customerPhone,
    required String customerEmail,
    required String deliveryAddress,
    String? notes,
  }) async {
    if (_userId == null) {
      _setError('Người dùng chưa đăng nhập');
      return null;
    }

    _setLoading(true);
    _clearError();

    try {
      // Check stock availability first
      final stockCheckResult = await _checkStockAvailability(items);
      if (!stockCheckResult['success']) {
        _setError(stockCheckResult['message']);
        _setLoading(false);
        return null;
      }

      // Calculate totals
      final subtotal = items.fold<double>(
        0.0,
        (sum, item) => sum + (item.price * item.quantity),
      );
      const shippingFee = 30000.0;
      final total = subtotal + shippingFee;

      // Create order items
      final orderItems = items.map((item) => app_order.OrderItem(
        productId: item.productId,
        productName: item.productName,
        productImage: item.productImage,
        price: item.price,
        quantity: item.quantity,
        color: item.color,
        size: item.size,
      )).toList();

      // Create order
      final order = app_order.Order(
        id: '', // Will be set by Firestore
        userId: _userId!,
        items: orderItems,
        status: app_order.OrderStatus.pending,
        subtotal: subtotal,
        shippingFee: shippingFee,
        total: total,
        customerName: customerName,
        customerPhone: customerPhone,
        customerEmail: customerEmail,
        deliveryAddress: deliveryAddress,
        notes: notes,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Use batch write to avoid transaction timeout issues
      String? orderId;
      
      try {
        // First, do a final stock check without transaction
        final stockCheckResult = await _checkStockAvailabilityDetailed(items);
        if (!stockCheckResult['success']) {
          _setError(stockCheckResult['message']);
          _setLoading(false);
          return null;
        }
        
        // Create batch write
        final batch = _firestore.batch();
        
        // Create order document
        final orderRef = _firestore.collection('orders').doc();
        orderId = orderRef.id;
        final finalOrder = order.copyWith(id: orderId!);
        batch.set(orderRef, finalOrder.toMap());
        
        // Update stock quantities
        final Map<String, int> productQuantities = {};
        for (final item in items) {
          productQuantities[item.productId] = 
              (productQuantities[item.productId] ?? 0) + item.quantity;
        }
        
        for (final entry in productQuantities.entries) {
          final productId = entry.key;
          final quantity = entry.value;
          final productRef = _firestore.collection('products').doc(productId);
          
          batch.update(productRef, {
            'stockQuantity': FieldValue.increment(-quantity),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        
        // Commit batch with retry mechanism
        await _commitBatchWithRetry(batch);
        
      } catch (e) {
        _setError('Không thể đặt hàng: ${e.toString()}');
        _setLoading(false);
        return null;
      }
      
      // Add to local list
      final updatedOrder = order.copyWith(id: orderId!);
      _orders.insert(0, updatedOrder);

      _setLoading(false);
      return orderId;
    } catch (e) {
      _setError('Không thể đặt hàng: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  Future<void> loadUserOrders() async {
    if (_userId == null) return;

    _setLoading(true);
    _clearError();

    try {
      // Try to load from Firestore - simplified query to avoid composite index requirement
      final querySnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: _userId)
          .get();

      final orders = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return app_order.Order.fromMap({...data, 'id': doc.id});
      }).toList();
      
      // Sort in memory to avoid index requirement
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _orders = orders;
    } catch (e) {
      _setError('Không thể tải danh sách đơn hàng: ${e.toString()}');
      _orders = [];
    }

    _setLoading(false);
  }

  Future<void> loadAllOrders() async {
    _setLoading(true);
    _clearError();

    try {
      // Try to load all orders from Firestore
      final querySnapshot = await _firestore
          .collection('orders')
          .get();

      final orders = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return app_order.Order.fromMap({...data, 'id': doc.id});
      }).toList();
      
      // Sort in memory to avoid index requirement
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _orders = orders;
    } catch (e) {
      _setError('Không thể tải tất cả đơn hàng: ${e.toString()}');
      _orders = [];
    }

    _setLoading(false);
  }

  Future<bool> updateOrderStatus(String orderId, app_order.OrderStatus newStatus) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the order
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) {
        _setError('Không tìm thấy đơn hàng');
        _setLoading(false);
        return false;
      }

      final order = _orders[orderIndex];
      final oldStatus = order.status;
      
      // Update status
      final updatedOrder = order.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      // Handle stock restoration if order is being cancelled by admin
      if (oldStatus != app_order.OrderStatus.cancelled && 
          newStatus == app_order.OrderStatus.cancelled) {
        // Use batch write to restore stock
        try {
          final batch = _firestore.batch();
          
          // Update order status
          final orderRef = _firestore.collection('orders').doc(orderId);
          batch.update(orderRef, updatedOrder.toMap());
          
          // Restore stock quantities using FieldValue.increment
          final Map<String, int> productQuantities = {};
          for (final item in order.items) {
            productQuantities[item.productId] = 
                (productQuantities[item.productId] ?? 0) + item.quantity;
          }
          
          for (final entry in productQuantities.entries) {
            final productId = entry.key;
            final quantity = entry.value;
            final productRef = _firestore.collection('products').doc(productId);
            
            batch.update(productRef, {
              'stockQuantity': FieldValue.increment(quantity),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          
          await _commitBatchWithRetry(batch);
        } catch (e) {
          _setError('Không thể cập nhật trạng thái đơn hàng: ${e.toString()}');
          _setLoading(false);
          return false;
        }
      } else {
        // Simple status update without stock changes
        try {
          await _firestore
              .collection('orders')
              .doc(orderId)
              .update(updatedOrder.toMap());
        } catch (e) {
          _setError('Không thể cập nhật trạng thái đơn hàng: ${e.toString()}');
          _setLoading(false);
          return false;
        }
      }

      // Update local list
      _orders[orderIndex] = updatedOrder;
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật trạng thái đơn hàng: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    if (_userId == null) {
      _setError('Người dùng chưa đăng nhập');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // Find the order
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) {
        _setError('Không tìm thấy đơn hàng');
        _setLoading(false);
        return false;
      }

      final order = _orders[orderIndex];
      
      // Check if order can be cancelled
      if (order.status != app_order.OrderStatus.pending) {
        _setError('Chỉ có thể hủy đơn hàng đang chờ xác nhận');
        _setLoading(false);
        return false;
      }

      // Use batch write to cancel order and restore stock
      try {
        final batch = _firestore.batch();
        
        // Update order status to cancelled
        final orderRef = _firestore.collection('orders').doc(orderId);
        final updatedOrder = order.copyWith(
          status: app_order.OrderStatus.cancelled,
          updatedAt: DateTime.now(),
        );
        batch.update(orderRef, updatedOrder.toMap());
        
        // Restore stock quantities using FieldValue.increment
        final Map<String, int> productQuantities = {};
        for (final item in order.items) {
          productQuantities[item.productId] = 
              (productQuantities[item.productId] ?? 0) + item.quantity;
        }
        
        for (final entry in productQuantities.entries) {
          final productId = entry.key;
          final quantity = entry.value;
          final productRef = _firestore.collection('products').doc(productId);
          
          batch.update(productRef, {
            'stockQuantity': FieldValue.increment(quantity),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        
        await _commitBatchWithRetry(batch);
      } catch (e) {
        _setError('Không thể hủy đơn hàng: ${e.toString()}');
        _setLoading(false);
        return false;
      }

      // Update local list
      final updatedOrder = order.copyWith(
        status: app_order.OrderStatus.cancelled,
        updatedAt: DateTime.now(),
      );
      _orders[orderIndex] = updatedOrder;
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể hủy đơn hàng: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  app_order.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<app_order.Order> getOrdersByStatus(app_order.OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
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
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  /// Check if all items have sufficient stock (basic check)
  Future<Map<String, dynamic>> _checkStockAvailability(List<CartItem> items) async {
    try {
      // Group items by product to handle multiple items of same product
      final Map<String, int> productQuantities = {};
      for (final item in items) {
        productQuantities[item.productId] = 
            (productQuantities[item.productId] ?? 0) + item.quantity;
      }
      
      // Check each unique product
      for (final entry in productQuantities.entries) {
        final productId = entry.key;
        final totalQuantity = entry.value;
        
        final productDoc = await _firestore
            .collection('products')
            .doc(productId)
            .get();
        
        if (!productDoc.exists) {
          final productName = items.firstWhere((item) => item.productId == productId).productName;
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" không tồn tại',
          };
        }
        
        final productData = productDoc.data()!;
        final stockQuantity = productData['stockQuantity'] ?? 0;
        final productName = productData['name'] ?? 'Unknown';
        
        if (stockQuantity < totalQuantity) {
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" chỉ còn $stockQuantity, không đủ số lượng yêu cầu ($totalQuantity)',
          };
        }
        
        // Also check if product is still active
        final isActive = productData['isActive'] ?? true;
        if (!isActive) {
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" hiện không còn bán',
          };
        }
      }
      
      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi khi kiểm tra tồn kho: ${e.toString()}',
      };
    }
  }
  
  /// Detailed stock check with real-time data
  Future<Map<String, dynamic>> _checkStockAvailabilityDetailed(List<CartItem> items) async {
    try {
      // Group items by product to handle multiple items of same product
      final Map<String, int> productQuantities = {};
      for (final item in items) {
        productQuantities[item.productId] = 
            (productQuantities[item.productId] ?? 0) + item.quantity;
      }
      
      // Get fresh data from Firestore
      final productIds = productQuantities.keys.toList();
      final futures = productIds.map((id) => 
        _firestore.collection('products').doc(id).get()
      );
      
      final docs = await Future.wait(futures);
      
      for (int i = 0; i < docs.length; i++) {
        final doc = docs[i];
        final productId = productIds[i];
        final totalQuantity = productQuantities[productId]!;
        
        if (!doc.exists) {
          final productName = items.firstWhere((item) => item.productId == productId).productName;
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" không tồn tại',
          };
        }
        
        final productData = doc.data()!;
        final stockQuantity = productData['stockQuantity'] ?? 0;
        final productName = productData['name'] ?? 'Unknown';
        
        if (stockQuantity < totalQuantity) {
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" chỉ còn $stockQuantity, không đủ số lượng yêu cầu ($totalQuantity)',
          };
        }
        
        // Also check if product is still active
        final isActive = productData['isActive'] ?? true;
        if (!isActive) {
          return {
            'success': false,
            'message': 'Sản phẩm "$productName" hiện không còn bán',
          };
        }
      }
      
      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi khi kiểm tra tồn kho: ${e.toString()}',
      };
    }
  }
  
  /// Commit batch with retry mechanism
  Future<void> _commitBatchWithRetry(WriteBatch batch, {int maxRetries = 3}) async {
    int attempts = 0;
    
    while (attempts < maxRetries) {
      try {
        await batch.commit();
        return; // Success, exit function
      } catch (e) {
        attempts++;
        debugPrint('Batch commit attempt $attempts failed: $e');
        
        if (attempts >= maxRetries) {
          throw e; // Re-throw on final attempt
        }
        
        // Wait before retry with exponential backoff
        await Future.delayed(Duration(milliseconds: 500 * attempts));
      }
    }
  }

}