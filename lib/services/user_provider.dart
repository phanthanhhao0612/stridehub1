import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<AppUser> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AppUser> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasUsers => _users.isNotEmpty;

  List<AppUser> get clientUsers => _users.where((user) => user.role == UserRole.client).toList();
  List<AppUser> get adminUsers => _users.where((user) => user.role == UserRole.admin).toList();

  Future<void> loadAllUsers() async {
    _setLoading(true);
    _clearError();

    try {
      // Try to load all users from Firestore
      final querySnapshot = await _firestore
          .collection('users')
          .get();

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return AppUser.fromMap({...data, 'id': doc.id});
      }).toList();
      
      // Sort by creation date (newest first)
      users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _users = users;
    } catch (e) {
      _setError('Không thể tải danh sách người dùng: ${e.toString()}');
      _users = [];
    }

    _setLoading(false);
  }

  Future<bool> toggleUserStatus(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the user
      final userIndex = _users.indexWhere((user) => user.id == userId);
      if (userIndex == -1) {
        _setError('Không tìm thấy người dùng');
        _setLoading(false);
        return false;
      }

      final user = _users[userIndex];
      
      // Toggle isActive status
      final updatedUser = user.copyWith(
        isActive: !user.isActive,
        updatedAt: DateTime.now(),
      );

      // Update in Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .update(updatedUser.toMap());

      // Update local list
      _users[userIndex] = updatedUser;
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật trạng thái người dùng: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateUserRole(String userId, UserRole newRole) async {
    _setLoading(true);
    _clearError();

    try {
      // Find the user
      final userIndex = _users.indexWhere((user) => user.id == userId);
      if (userIndex == -1) {
        _setError('Không tìm thấy người dùng');
        _setLoading(false);
        return false;
      }

      final user = _users[userIndex];
      
      // Update role
      final updatedUser = user.copyWith(
        role: newRole,
        updatedAt: DateTime.now(),
      );

      // Update in Firestore (fallback to local update if not available)
      try {
        await _firestore
            .collection('users')
            .doc(userId)
            .update(updatedUser.toMap());
      } catch (e) {
        debugPrint('Failed to update user role in Firestore: $e');
      }

      // Update local list
      _users[userIndex] = updatedUser;
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Không thể cập nhật vai trò người dùng: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  AppUser? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  List<AppUser> searchUsers(String query) {
    if (query.isEmpty) return _users;
    
    return _users.where((user) =>
      user.fullName.toLowerCase().contains(query.toLowerCase()) ||
      user.email.toLowerCase().contains(query.toLowerCase())
    ).toList();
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

}