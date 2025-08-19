 import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';
import 'auth_service.dart';
import 'admin_verification_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthService? _authService;
  AdminVerificationService? _adminVerificationService;
  
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFirebaseInitialized = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isClient => _currentUser?.role == UserRole.client;
  bool get isFirebaseInitialized => _isFirebaseInitialized;

  AuthProvider() {
    _initializeFirebase();
  }

  void _initializeFirebase() async {
    try {
      // Wait a bit for Firebase to be initialized
      await Future.delayed(const Duration(milliseconds: 500));
      _authService = AuthService();
      _adminVerificationService = AdminVerificationService();
      _isFirebaseInitialized = true;
      _initAuthListener();
      debugPrint('Firebase services initialized successfully');
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
      _setError('Không thể khởi tạo dịch vụ xác thực');
      _isFirebaseInitialized = false;
      notifyListeners();
    }
  }

  void _initAuthListener() {
    try {
      if (_authService == null) return;
      
      _authService!.authStateChanges.listen((User? user) async {
        if (user != null) {
          try {
            _currentUser = await _authService!.getCurrentAppUser();
          } catch (e) {
            _errorMessage = e.toString();
          }
        } else {
          _currentUser = null;
        }
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Auth listener failed: $e');
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService == null) {
        throw Exception('Dịch vụ xác thực chưa sẵn sàng');
      }
      
      // Firebase authentication
      _currentUser = await _authService!.signInWithEmailAndPassword(email, password);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    UserRole role = UserRole.client,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        // Real Firebase authentication
        _currentUser = await _authService!.signUpWithEmailAndPassword(
          email: email,
          password: password,
          fullName: fullName,
          phone: phone,
          role: role,
        );
      } else {
        // Demo mode for emulator
        await Future.delayed(const Duration(milliseconds: 1000)); // Simulate network delay
        
        // Create demo user
        final now = DateTime.now();
        _currentUser = AppUser(
          id: 'demo_${email.hashCode}',
          email: email,
          fullName: fullName,
          phone: phone,
          role: role,
          createdAt: now,
          updatedAt: now,
        );
        debugPrint('Demo user registered: ${_currentUser!.fullName}');
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        // Real Firebase password reset
        await _authService!.sendPasswordResetEmail(email);
      } else {
        // Demo mode - just simulate success
        await Future.delayed(const Duration(milliseconds: 500));
        debugPrint('Demo password reset email sent to: $email');
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      if (_authService != null) {
        await _authService!.signOut();
      } else {
        // Demo mode - just clear current user
        debugPrint('Demo user signed out');
      }
      _currentUser = null;
    } catch (e) {
      _setError(e.toString());
    }
    _setLoading(false);
  }

  Future<bool> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        // Real Firebase profile update
        await _authService!.updateProfile(
          fullName: fullName,
          phone: phone,
          address: address,
        );
      } else {
        // Demo mode - just simulate delay
        await Future.delayed(const Duration(milliseconds: 500));
        debugPrint('Demo profile updated for: $fullName');
      }
      
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          fullName: fullName,
          phone: phone,
          address: address,
          updatedAt: DateTime.now(),
        );
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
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

  /// Verifies if current user should have admin privileges
  Future<bool> verifyCurrentUserAdminRole() async {
    if (_currentUser == null || !_currentUser!.isActive) {
      return false;
    }

    // First check the user's role in the user object
    if (_currentUser!.role != UserRole.admin) {
      return false;
    }

    // If Firebase is available, verify with AdminVerificationService
    if (_adminVerificationService != null) {
      try {
        final isVerifiedAdmin = await _adminVerificationService!.verifyAdminRole(_currentUser!.id);
        if (!isVerifiedAdmin) {
          // Role verification failed - demote user to client
          _currentUser = _currentUser!.copyWith(role: UserRole.client);
          notifyListeners();
          return false;
        }
      } catch (e) {
        debugPrint('Admin verification service unavailable, using local role: $e');
      }
    }

    return true;
  }


  /// Logs admin activity if verification service is available
  Future<void> logAdminActivity({
    required String action,
    String? targetUserId,
    String? targetType,
    Map<String, dynamic>? details,
  }) async {
    if (_adminVerificationService != null && 
        _currentUser != null && 
        _currentUser!.role == UserRole.admin) {
      try {
        await _adminVerificationService!.logAdminAction(
          adminUserId: _currentUser!.id,
          action: action,
          targetUserId: targetUserId,
          targetType: targetType,
          details: details,
        );
      } catch (e) {
        debugPrint('Failed to log admin activity: $e');
      }
    }
  }

  /// Creates a super admin account (for initial setup)
  Future<bool> createSuperAdmin({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // First create the user account
      final success = await signUp(
        email: email,
        password: password,
        fullName: fullName,
        role: UserRole.admin,
      );

      if (success && _adminVerificationService != null && _currentUser != null) {
        // Grant super admin permissions
        await _adminVerificationService!.grantAdminRole(
          _currentUser!.id,
          grantedBy: 'system',
          permissions: AdminVerificationService.getSuperAdminPermissions(),
        );
      }

      _setLoading(false);
      return success;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Gets admin verification service for external use
  AdminVerificationService? get adminVerificationService => _adminVerificationService;

  /// Email verification methods
  Future<bool> sendEmailVerification() async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        await _authService!.sendEmailVerification();
      } else {
        // Demo mode - just simulate success
        await Future.delayed(const Duration(milliseconds: 500));
        debugPrint('Demo email verification sent');
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> reloadUser() async {
    if (_authService != null) {
      try {
        await _authService!.reloadUser();
        // Update current user info
        _currentUser = await _authService!.getCurrentAppUser();
        notifyListeners();
      } catch (e) {
        _setError(e.toString());
      }
    }
  }

  bool get isEmailVerified => _authService?.isEmailVerified ?? true; // Always true in demo mode

  /// Password management
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        await _authService!.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
      } else {
        // Demo mode - just simulate success
        await Future.delayed(const Duration(milliseconds: 1000));
        debugPrint('Demo password changed');
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Email update
  Future<bool> updateEmail(String newEmail, String currentPassword) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        await _authService!.updateEmail(newEmail, currentPassword);
        // Update current user
        _currentUser = await _authService!.getCurrentAppUser();
      } else {
        // Demo mode - update local user
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(
            email: newEmail,
            updatedAt: DateTime.now(),
          );
        }
        await Future.delayed(const Duration(milliseconds: 1000));
        debugPrint('Demo email updated to: $newEmail');
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Account deletion
  Future<bool> deleteAccount(String currentPassword) async {
    _setLoading(true);
    _clearError();

    try {
      if (_authService != null) {
        await _authService!.deleteAccount(currentPassword);
      } else {
        // Demo mode - just simulate success
        await Future.delayed(const Duration(milliseconds: 1000));
        debugPrint('Demo account deleted');
      }
      
      _currentUser = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}