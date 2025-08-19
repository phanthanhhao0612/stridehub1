import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

/// Service for handling security-related operations and rule validation
class SecurityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Validates user permissions for a specific operation
  Future<bool> validateUserPermission({
    required String userId,
    required String operation,
    String? targetCollection,
    String? targetDocumentId,
    Map<String, dynamic>? context,
  }) async {
    try {
      // Get user data
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        debugPrint('Security: User not found: $userId');
        return false;
      }

      final userData = userDoc.data()!;
      final user = AppUser.fromMap({...userData, 'id': userId});

      // Check if user is active
      if (!user.isActive) {
        debugPrint('Security: User is inactive: $userId');
        return false;
      }

      // Validate based on operation type
      switch (operation) {
        case 'read_user':
          return _validateReadUser(user, targetDocumentId);
        case 'update_user':
          return _validateUpdateUser(user, targetDocumentId, context);
        case 'read_products':
          return true; // Anyone can read active products
        case 'manage_products':
          return await _validateAdminOperation(user, 'manage_products');
        case 'manage_categories':
          return await _validateAdminOperation(user, 'manage_categories');
        case 'manage_orders':
          return await _validateAdminOperation(user, 'manage_orders');
        case 'manage_users':
          return await _validateAdminOperation(user, 'manage_users');
        case 'read_order':
          return _validateReadOrder(user, targetDocumentId);
        case 'create_order':
          return user.role == UserRole.client;
        case 'update_order':
          return await _validateUpdateOrder(user, targetDocumentId, context);
        default:
          debugPrint('Security: Unknown operation: $operation');
          return false;
      }
    } catch (e) {
      debugPrint('Security validation error: $e');
      return false;
    }
  }

  /// Validates if user can read another user's data
  bool _validateReadUser(AppUser user, String? targetUserId) {
    // Users can read their own data
    if (targetUserId == user.id) return true;
    
    // Admins can read all user data
    return user.role == UserRole.admin;
  }

  /// Validates if user can update user data
  bool _validateUpdateUser(AppUser user, String? targetUserId, Map<String, dynamic>? context) {
    // Users can update their own profile (with restrictions)
    if (targetUserId == user.id) {
      // Check if trying to change restricted fields
      if (context != null) {
        final restrictedFields = ['role', 'isActive', 'id'];
        return !restrictedFields.any((field) => context.containsKey(field));
      }
      return true;
    }
    
    // Admins can update any user
    return user.role == UserRole.admin;
  }

  /// Validates admin operations
  Future<bool> _validateAdminOperation(AppUser user, String permission) async {
    if (user.role != UserRole.admin) return false;

    try {
      // Check if admin role is verified
      final adminRoleDoc = await _firestore
          .collection('admin_roles')
          .doc(user.id)
          .get();

      if (!adminRoleDoc.exists) return false;

      final adminRoleData = adminRoleDoc.data()!;
      if (!adminRoleData['isActive']) return false;

      // Check expiration
      final expiresAt = adminRoleData['expiresAt'] as Timestamp?;
      if (expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
        return false;
      }

      // Check specific permission
      final permissions = adminRoleData['permissions'] as Map<String, dynamic>? ?? {};
      return permissions[permission] == true;
    } catch (e) {
      debugPrint('Admin validation error: $e');
      return false;
    }
  }

  /// Validates if user can read order
  bool _validateReadOrder(AppUser user, String? orderId) {
    // This would need to fetch the order and check ownership
    // For now, assume admins can read all, users can read their own
    return user.role == UserRole.admin;
    // In real implementation:
    // - Get order document
    // - Check if order.userId == user.id OR user is admin
  }

  /// Validates if user can update order
  Future<bool> _validateUpdateOrder(AppUser user, String? orderId, Map<String, dynamic>? context) async {
    if (user.role == UserRole.admin) return true;

    // Users can only update their own orders in specific ways
    if (orderId == null) return false;

    try {
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();
      if (!orderDoc.exists) return false;

      final orderData = orderDoc.data()!;
      
      // Check ownership
      if (orderData['userId'] != user.id) return false;

      // Check if order is still pending (users can only modify pending orders)
      if (orderData['status'] != 'pending') return false;

      // Check what fields are being updated
      if (context != null) {
        final allowedFields = ['notes', 'deliveryAddress', 'customerPhone'];
        return context.keys.every((key) => allowedFields.contains(key));
      }

      return true;
    } catch (e) {
      debugPrint('Order update validation error: $e');
      return false;
    }
  }

  /// Logs security events for audit
  Future<void> logSecurityEvent({
    required String userId,
    required String event,
    required String resource,
    bool allowed = false,
    String? reason,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('security_logs').add({
        'userId': userId,
        'event': event,
        'resource': resource,
        'allowed': allowed,
        'reason': reason,
        'metadata': metadata ?? {},
        'timestamp': FieldValue.serverTimestamp(),
        'userAgent': null, // Could be implemented
        'ipAddress': null, // Could be implemented
      });
    } catch (e) {
      debugPrint('Security logging error: $e');
    }
  }

  /// Checks for suspicious activity patterns
  Future<bool> checkSuspiciousActivity(String userId) async {
    try {
      final now = DateTime.now();
      final oneHourAgo = now.subtract(const Duration(hours: 1));

      // Check failed login attempts in the last hour
      final failedAttempts = await _firestore
          .collection('security_logs')
          .where('userId', isEqualTo: userId)
          .where('event', isEqualTo: 'login_failed')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(oneHourAgo))
          .get();

      // If more than 5 failed attempts in an hour, flag as suspicious
      if (failedAttempts.docs.length > 5) {
        await logSecurityEvent(
          userId: userId,
          event: 'suspicious_activity_detected',
          resource: 'auth',
          allowed: false,
          reason: 'Too many failed login attempts',
          metadata: {'failed_attempts': failedAttempts.docs.length},
        );
        return true;
      }

      // Check for rapid successive actions
      final recentActions = await _firestore
          .collection('security_logs')
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThan: Timestamp.fromDate(now.subtract(const Duration(minutes: 5))))
          .get();

      // If more than 50 actions in 5 minutes, flag as suspicious
      if (recentActions.docs.length > 50) {
        await logSecurityEvent(
          userId: userId,
          event: 'suspicious_activity_detected',
          resource: 'general',
          allowed: false,
          reason: 'Too many rapid actions',
          metadata: {'actions_count': recentActions.docs.length},
        );
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Suspicious activity check error: $e');
      return false;
    }
  }

  /// Rate limiting check
  Future<bool> checkRateLimit({
    required String userId,
    required String operation,
    int maxRequests = 100,
    Duration timeWindow = const Duration(hours: 1),
  }) async {
    try {
      final now = DateTime.now();
      final windowStart = now.subtract(timeWindow);

      final recentRequests = await _firestore
          .collection('security_logs')
          .where('userId', isEqualTo: userId)
          .where('event', isEqualTo: operation)
          .where('timestamp', isGreaterThan: Timestamp.fromDate(windowStart))
          .get();

      if (recentRequests.docs.length >= maxRequests) {
        await logSecurityEvent(
          userId: userId,
          event: 'rate_limit_exceeded',
          resource: operation,
          allowed: false,
          reason: 'Exceeded $maxRequests requests in ${timeWindow.inMinutes} minutes',
          metadata: {'request_count': recentRequests.docs.length},
        );
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Rate limit check error: $e');
      return true; // Allow on error to avoid blocking legitimate users
    }
  }

  /// Validates data integrity and format
  bool validateDataIntegrity(String collection, Map<String, dynamic> data) {
    switch (collection) {
      case 'users':
        return _validateUserData(data);
      case 'products':
        return _validateProductData(data);
      case 'orders':
        return _validateOrderData(data);
      case 'categories':
        return _validateCategoryData(data);
      default:
        return true;
    }
  }

  bool _validateUserData(Map<String, dynamic> data) {
    // Required fields
    final requiredFields = ['email', 'fullName', 'role', 'isActive'];
    if (!requiredFields.every((field) => data.containsKey(field))) {
      return false;
    }

    // Email format validation
    final email = data['email'] as String?;
    if (email == null || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return false;
    }

    // Role validation
    final role = data['role'] as String?;
    if (role == null || !['admin', 'client'].contains(role)) {
      return false;
    }

    return true;
  }

  bool _validateProductData(Map<String, dynamic> data) {
    final requiredFields = ['name', 'price', 'categoryId', 'brand', 'stockQuantity'];
    if (!requiredFields.every((field) => data.containsKey(field))) {
      return false;
    }

    // Price validation
    final price = data['price'];
    if (price is! num || price < 0) {
      return false;
    }

    // Stock quantity validation
    final stock = data['stockQuantity'];
    if (stock is! int || stock < 0) {
      return false;
    }

    return true;
  }

  bool _validateOrderData(Map<String, dynamic> data) {
    final requiredFields = ['userId', 'items', 'total', 'status'];
    if (!requiredFields.every((field) => data.containsKey(field))) {
      return false;
    }

    // Total validation
    final total = data['total'];
    if (total is! num || total < 0) {
      return false;
    }

    // Status validation
    final status = data['status'] as String?;
    final validStatuses = ['pending', 'confirmed', 'shipping', 'delivered', 'cancelled'];
    if (status == null || !validStatuses.contains(status)) {
      return false;
    }

    return true;
  }

  bool _validateCategoryData(Map<String, dynamic> data) {
    final requiredFields = ['name', 'description', 'isActive'];
    return requiredFields.every((field) => data.containsKey(field));
  }

  /// Cleanup old security logs
  Future<void> cleanupSecurityLogs({int daysToKeep = 90}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
      
      final oldLogs = await _firestore
          .collection('security_logs')
          .where('timestamp', isLessThan: Timestamp.fromDate(cutoffDate))
          .get();

      final batch = _firestore.batch();
      for (final doc in oldLogs.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      debugPrint('Cleaned up ${oldLogs.docs.length} old security logs');
    } catch (e) {
      debugPrint('Security log cleanup error: $e');
    }
  }
}