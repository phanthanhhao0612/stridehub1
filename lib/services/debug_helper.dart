import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../core/constants/app_constants.dart';
import 'admin_verification_service.dart';

/// Debug helper to fix admin account issues
class DebugHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final AdminVerificationService _adminService = AdminVerificationService();

  /// Create admin user record for existing Firebase Auth user
  static Future<void> createAdminUserRecord({
    required String userId,
    required String email,
    required String fullName,
    String? phone,
  }) async {
    try {
      final now = DateTime.now();
      final adminUser = AppUser(
        id: userId,
        email: email,
        fullName: fullName,
        phone: phone,
        role: UserRole.admin,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      // Create user record in Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .set(adminUser.toFirestore());

      // Grant admin role
      await _adminService.grantAdminRole(
        userId,
        grantedBy: 'system',
        permissions: AdminVerificationService.getSuperAdminPermissions(),
      );

      debugPrint('✅ Admin user created successfully:');
      debugPrint('   User ID: $userId');
      debugPrint('   Email: $email');
      debugPrint('   Name: $fullName');
      debugPrint('   Role: admin');
    } catch (e) {
      debugPrint('❌ Error creating admin user: $e');
    }
  }

  /// Check and fix user record for hungvo@gmail.com
  static Future<void> fixHungVoAdminAccount() async {
    const userId = 'vHiu9JXNIxSjIrX4SvhW390ZCfr2';
    const email = 'hungvo@gmail.com';
    const fullName = 'Hung Vo Admin';

    try {
      // Check if user record exists
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        debugPrint('🔧 User record not found, creating...');
        await createAdminUserRecord(
          userId: userId,
          email: email,
          fullName: fullName,
        );
      } else {
        debugPrint('📋 User record exists, checking role...');
        final userData = userDoc.data()!;
        final userRole = userData['role'] as String?;
        
        if (userRole != 'admin') {
          debugPrint('🔧 Updating user role to admin...');
          await _firestore
              .collection(AppConstants.usersCollection)
              .doc(userId)
              .update({
            'role': 'admin',
            'updatedAt': Timestamp.now(),
          });
        }

        // Ensure admin role verification exists
        final hasAdminRole = await _adminService.verifyAdminRole(userId);
        if (!hasAdminRole) {
          debugPrint('🔧 Granting admin role verification...');
          await _adminService.grantAdminRole(
            userId,
            grantedBy: 'system',
            permissions: AdminVerificationService.getSuperAdminPermissions(),
          );
        }
        
        debugPrint('✅ hungvo@gmail.com admin account fixed!');
      }
    } catch (e) {
      debugPrint('❌ Error fixing hungvo admin account: $e');
    }
  }

  /// List all users for debugging
  static Future<void> listAllUsers() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .get();

      debugPrint('📋 All users in database:');
      for (final doc in snapshot.docs) {
        final data = doc.data();
        debugPrint('   ID: ${doc.id}');
        debugPrint('   Email: ${data['email']}');
        debugPrint('   Name: ${data['fullName']}');
        debugPrint('   Role: ${data['role']}');
        debugPrint('   Active: ${data['isActive']}');
        debugPrint('   ---');
      }
    } catch (e) {
      debugPrint('❌ Error listing users: $e');
    }
  }

  /// Check admin role verification for a user
  static Future<void> checkAdminVerification(String userId) async {
    try {
      final hasRole = await _adminService.verifyAdminRole(userId);
      final roleDetails = await _adminService.getAdminRoleDetails(userId);
      
      debugPrint('🔐 Admin verification for $userId:');
      debugPrint('   Has admin role: $hasRole');
      debugPrint('   Role details: $roleDetails');
    } catch (e) {
      debugPrint('❌ Error checking admin verification: $e');
    }
  }
}