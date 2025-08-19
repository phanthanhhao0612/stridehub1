import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AppUser?> getCurrentAppUser() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();
      
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin người dùng: $e');
    }
  }

  Future<AppUser> signInWithEmailAndPassword(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('Đăng nhập thất bại');

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        throw Exception('Người dùng không tồn tại trong hệ thống');
      }

      final appUser = AppUser.fromFirestore(doc);
      
      if (!appUser.isActive) {
        await signOut();
        throw Exception('Tài khoản đã bị khóa');
      }

      await _saveUserToPrefs(appUser);
      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Lỗi đăng nhập: $e');
    }
  }

  Future<AppUser> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    UserRole role = UserRole.client,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('Đăng ký thất bại');

      final now = DateTime.now();
      final appUser = AppUser(
        id: user.uid,
        email: email,
        fullName: fullName,
        phone: phone,
        role: role,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(appUser.toFirestore());

      await _saveUserToPrefs(appUser);
      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Lỗi đăng ký: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> sendEmailVerification() async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> reloadUser() async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      await user.reload();
    } catch (e) {
      throw Exception('Lỗi tải lại thông tin người dùng: $e');
    }
  }

  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      // Re-authenticate user before changing password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Change password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> updateEmail(String newEmail, String currentPassword) async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      // Re-authenticate user before changing email
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update email in Firebase Auth
      await user.updateEmail(newEmail);

      // Update email in Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'email': newEmail,
        'updatedAt': Timestamp.now(),
      });

      // Send verification email to new address
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> deleteAccount(String currentPassword) async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      // Re-authenticate user before deleting account
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Mark user as inactive in Firestore (soft delete)
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'isActive': false,
        'deletedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Delete Firebase Auth account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _clearUserFromPrefs();
    } catch (e) {
      throw Exception('Lỗi đăng xuất: $e');
    }
  }

  Future<void> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi cập nhật thông tin: $e');
    }
  }

  Future<void> _saveUserToPrefs(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userRoleKey, user.role.name);
    await prefs.setString(AppConstants.userIdKey, user.id);
  }

  Future<void> _clearUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.userRoleKey);
    await prefs.remove(AppConstants.userIdKey);
  }

  Exception _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('Không tìm thấy tài khoản với email này');
      case 'wrong-password':
        return Exception('Mật khẩu không chính xác');
      case 'email-already-in-use':
        return Exception('Email đã được sử dụng');
      case 'weak-password':
        return Exception('Mật khẩu quá yếu (ít nhất 6 ký tự)');
      case 'invalid-email':
        return Exception('Định dạng email không hợp lệ');
      case 'user-disabled':
        return Exception('Tài khoản đã bị vô hiệu hóa');
      case 'too-many-requests':
        return Exception('Quá nhiều yêu cầu. Vui lòng thử lại sau');
      case 'operation-not-allowed':
        return Exception('Phương thức đăng nhập này không được hỗ trợ');
      case 'requires-recent-login':
        return Exception('Vui lòng đăng nhập lại để thực hiện thao tác này');
      case 'email-already-exists':
        return Exception('Email đã tồn tại');
      case 'invalid-password':
        return Exception('Mật khẩu hiện tại không chính xác');
      case 'network-request-failed':
        return Exception('Lỗi kết nối mạng. Vui lòng kiểm tra kết nối internet');
      case 'user-token-expired':
        return Exception('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại');
      case 'invalid-verification-code':
        return Exception('Mã xác thực không hợp lệ');
      case 'invalid-verification-id':
        return Exception('ID xác thực không hợp lệ');
      case 'credential-already-in-use':
        return Exception('Thông tin đăng nhập đã được sử dụng');
      case 'invalid-credential':
        return Exception('Thông tin đăng nhập không hợp lệ');
      default:
        return Exception('Lỗi xác thực: ${e.message ?? e.code}');
    }
  }
}