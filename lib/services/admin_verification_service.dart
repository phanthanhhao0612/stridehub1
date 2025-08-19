import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

/// Service for handling admin role verification and security
class AdminVerificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  static const String _adminRoleCollection = 'admin_roles';
  static const String _adminActivityCollection = 'admin_activity';

  /// Verifies if a user should have admin privileges
  /// This includes checking Firestore for admin role assignment
  Future<bool> verifyAdminRole(String userId) async {
    try {
      // Check if user exists in admin_roles collection
      final adminDoc = await _firestore
          .collection(_adminRoleCollection)
          .doc(userId)
          .get();

      if (!adminDoc.exists) {
        return false;
      }

      final data = adminDoc.data()!;
      final isActive = data['isActive'] ?? false;
      final expiresAt = data['expiresAt'] as Timestamp?;

      // Check if admin role is active
      if (!isActive) {
        return false;
      }

      // Check if admin role has expired
      if (expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error verifying admin role: $e');
      return false;
    }
  }

  /// Creates or updates admin role for a user
  Future<bool> grantAdminRole(
    String userId, {
    String? grantedBy,
    DateTime? expiresAt,
    Map<String, dynamic>? permissions,
  }) async {
    try {
      final now = DateTime.now();
      
      await _firestore.collection(_adminRoleCollection).doc(userId).set({
        'userId': userId,
        'isActive': true,
        'grantedAt': Timestamp.fromDate(now),
        'grantedBy': grantedBy,
        'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt) : null,
        'permissions': permissions ?? {},
        'updatedAt': Timestamp.fromDate(now),
      });

      // Log the admin role grant
      await _logAdminActivity(
        userId: grantedBy ?? 'system',
        action: 'GRANT_ADMIN_ROLE',
        targetUserId: userId,
        details: {
          'expiresAt': expiresAt?.toIso8601String(),
          'permissions': permissions,
        },
      );

      return true;
    } catch (e) {
      debugPrint('Error granting admin role: $e');
      return false;
    }
  }

  /// Revokes admin role from a user
  Future<bool> revokeAdminRole(String userId, {String? revokedBy}) async {
    try {
      await _firestore.collection(_adminRoleCollection).doc(userId).update({
        'isActive': false,
        'revokedAt': Timestamp.fromDate(DateTime.now()),
        'revokedBy': revokedBy,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Log the admin role revocation
      await _logAdminActivity(
        userId: revokedBy ?? 'system',
        action: 'REVOKE_ADMIN_ROLE',
        targetUserId: userId,
      );

      return true;
    } catch (e) {
      debugPrint('Error revoking admin role: $e');
      return false;
    }
  }

  /// Gets admin role details for a user
  Future<Map<String, dynamic>?> getAdminRoleDetails(String userId) async {
    try {
      final doc = await _firestore
          .collection(_adminRoleCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('Error getting admin role details: $e');
      return null;
    }
  }

  /// Lists all users with admin roles
  Future<List<Map<String, dynamic>>> getAllAdminUsers() async {
    try {
      final snapshot = await _firestore
          .collection(_adminRoleCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('grantedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      debugPrint('Error getting all admin users: $e');
      return [];
    }
  }

  /// Logs admin activity for audit purposes
  Future<void> _logAdminActivity({
    required String userId,
    required String action,
    String? targetUserId,
    Map<String, dynamic>? details,
  }) async {
    try {
      await _firestore.collection(_adminActivityCollection).add({
        'userId': userId,
        'action': action,
        'targetUserId': targetUserId,
        'details': details ?? {},
        'timestamp': Timestamp.fromDate(DateTime.now()),
        'ipAddress': null, // Could be implemented with additional package
        'userAgent': null, // Could be implemented with additional package
      });
    } catch (e) {
      debugPrint('Error logging admin activity: $e');
    }
  }

  /// Logs admin action for audit trail
  Future<void> logAdminAction({
    required String adminUserId,
    required String action,
    String? targetUserId,
    String? targetType,
    Map<String, dynamic>? details,
  }) async {
    await _logAdminActivity(
      userId: adminUserId,
      action: action,
      targetUserId: targetUserId,
      details: {
        'targetType': targetType,
        ...?details,
      },
    );
  }

  /// Gets admin activity logs
  Future<List<Map<String, dynamic>>> getAdminActivityLogs({
    String? userId,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore
          .collection(_adminActivityCollection)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      debugPrint('Error getting admin activity logs: $e');
      return [];
    }
  }

  /// Checks if user has specific admin permission
  Future<bool> hasAdminPermission(String userId, String permission) async {
    try {
      final roleDetails = await getAdminRoleDetails(userId);
      if (roleDetails == null || !(roleDetails['isActive'] ?? false)) {
        return false;
      }

      final permissions = roleDetails['permissions'] as Map<String, dynamic>? ?? {};
      return permissions[permission] == true;
    } catch (e) {
      debugPrint('Error checking admin permission: $e');
      return false;
    }
  }

  /// Creates default admin permissions structure
  static Map<String, dynamic> getDefaultAdminPermissions() {
    return {
      'manage_products': true,
      'manage_categories': true,
      'manage_orders': true,
      'manage_users': true,
      'view_analytics': true,
      'manage_notifications': true,
      'manage_admins': false, // Only super admins should have this
    };
  }

  /// Creates super admin permissions (all permissions)
  static Map<String, dynamic> getSuperAdminPermissions() {
    return {
      'manage_products': true,
      'manage_categories': true,
      'manage_orders': true,
      'manage_users': true,
      'view_analytics': true,
      'manage_notifications': true,
      'manage_admins': true,
    };
  }
}