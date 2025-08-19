import 'package:flutter/foundation.dart';
import '../models/notification.dart' as app_notification;
import 'notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  List<app_notification.AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;

  List<app_notification.AppNotification> get notifications => _notifications;
  List<app_notification.AppNotification> get userNotifications => _notifications;
  List<app_notification.AppNotification> get allNotifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get hasUnreadNotifications => unreadCount > 0;

  /// Initialize notification provider
  Future<void> initialize(String? userId) async {
    _currentUserId = userId;
    if (userId != null) {
      await loadNotifications();
      await _subscribeToTopics();
    }
  }

  /// Subscribe to FCM topics based on user role
  Future<void> _subscribeToTopics() async {
    try {
      // All users subscribe to general notifications
      await _notificationService.subscribeToTopic('all_users');
      
      // Additional subscriptions could be added based on user preferences
      debugPrint('Subscribed to notification topics');
    } catch (e) {
      debugPrint('Error subscribing to topics: $e');
    }
  }

  /// Load user notifications
  Future<void> loadNotifications() async {
    if (_currentUserId == null) return;

    _setLoading(true);
    _clearError();

    try {
      // Load from Firebase
      final notifications = await _notificationService.getUserNotifications(_currentUserId!);
      
      _notifications = notifications;
      _setLoading(false);
    } catch (e) {
      _setError('Không thể tải thông báo: ${e.toString()}');
      _notifications = [];
      _setLoading(false);
    }
  }

  /// Load notifications for a specific user
  Future<void> loadUserNotifications(String userId) async {
    _currentUserId = userId;
    await loadNotifications();
  }


  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationService.markNotificationAsRead(notificationId);
      
      // Update local notification
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      _setError('Không thể đánh dấu đã đọc: ${e.toString()}');
    }
  }

  /// Mark notification as read (alternative method name)
  Future<void> markNotificationAsRead(String notificationId) async {
    await markAsRead(notificationId);
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      final unreadNotifications = _notifications.where((n) => !n.isRead).toList();
      
      for (final notification in unreadNotifications) {
        await _notificationService.markNotificationAsRead(notification.id);
      }

      // Update local notifications
      _notifications = _notifications.map((n) => n.copyWith(
        isRead: true,
        readAt: n.readAt ?? DateTime.now(),
      )).toList();
      
      notifyListeners();
    } catch (e) {
      _setError('Không thể đánh dấu tất cả đã đọc: ${e.toString()}');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationService.deleteNotification(notificationId);
      
      // Remove from local list
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      _setError('Không thể xóa thông báo: ${e.toString()}');
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      // Delete all notifications for the user
      for (final notification in _notifications) {
        await _notificationService.deleteNotification(notification.id);
      }

      _notifications.clear();
      notifyListeners();
    } catch (e) {
      _setError('Không thể xóa tất cả thông báo: ${e.toString()}');
    }
  }

  /// Send notification to user (admin only)
  Future<bool> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      final success = await _notificationService.sendNotificationToUser(
        userId: userId,
        title: title,
        body: body,
        type: type,
        data: data,
      );

      if (success) {
        // If sending to current user, add to local list
        if (userId == _currentUserId) {
          final notification = app_notification.AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: title,
            body: body,
            type: type,
            userId: userId,
            targetAudience: 'specific',
            data: data ?? {},
            isRead: false,
            createdAt: DateTime.now(),
          );
          
          _notifications.insert(0, notification);
          notifyListeners();
        }
      }

      return success;
    } catch (e) {
      _setError('Không thể gửi thông báo: ${e.toString()}');
      return false;
    }
  }

  /// Send notification to all users (admin only)
  Future<bool> sendNotificationToAll({
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      final success = await _notificationService.sendNotificationToAll(
        title: title,
        body: body,
        type: type,
        data: data,
      );

      if (success) {
        // Add to local list
        final notification = app_notification.AppNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          body: body,
          type: type,
          targetAudience: 'all',
          data: data ?? {},
          isRead: false,
          createdAt: DateTime.now(),
        );
        
        _notifications.insert(0, notification);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _setError('Không thể gửi thông báo: ${e.toString()}');
      return false;
    }
  }

  /// Send notification to all client users (admin only)
  Future<bool> sendNotificationToClients({
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      final success = await _notificationService.sendNotificationToTopic(
        topic: 'clients',
        title: title,
        body: body,
        type: type,
        data: data,
      );

      if (success) {
        // Add to local list
        final notification = app_notification.AppNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          body: body,
          type: type,
          targetAudience: 'clients',
          data: data ?? {},
          isRead: false,
          createdAt: DateTime.now(),
        );
        
        _notifications.insert(0, notification);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _setError('Không thể gửi thông báo đến khách hàng: ${e.toString()}');
      return false;
    }
  }

  /// Send order status notification
  Future<void> sendOrderStatusNotification({
    required String userId,
    required String orderId,
    required String orderStatus,
    required String customerName,
  }) async {
    await _notificationService.sendOrderStatusNotification(
      userId: userId,
      orderId: orderId,
      orderStatus: orderStatus,
      customerName: customerName,
    );

    // Reload notifications to include the new one
    await loadNotifications();
  }

  /// Filter notifications by type
  List<app_notification.AppNotification> getNotificationsByType(String type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  /// Filter unread notifications
  List<app_notification.AppNotification> get unreadNotifications {
    return _notifications.where((n) => !n.isRead).toList();
  }

  /// Filter notifications by date range
  List<app_notification.AppNotification> getNotificationsByDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _notifications.where((n) {
      if (startDate != null && n.createdAt.isBefore(startDate)) return false;
      if (endDate != null && n.createdAt.isAfter(endDate)) return false;
      return true;
    }).toList();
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
  }

  void clearError() {
    _clearError();
  }

  /// Clean up when user logs out
  void dispose() {
    _notifications.clear();
    _currentUserId = null;
    _clearError();
    super.dispose();
  }
}