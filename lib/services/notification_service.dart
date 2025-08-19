import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notification.dart' as app_notification;
import '../core/constants/app_constants.dart';

/// Service for handling Firebase Cloud Messaging and local notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  bool _isInitialized = false;

  String? get fcmToken => _fcmToken;
  bool get isInitialized => _isInitialized;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _initializeLocalNotifications();
      await _initializeFCM();
      await _setupMessageHandlers();
      _isInitialized = true;
      debugPrint('Notification service initialized successfully');
    } catch (e) {
      debugPrint('Notification service initialization failed: $e');
      // Continue without notifications in demo mode
      _isInitialized = true;
    }
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    const androidChannel = AndroidNotificationChannel(
      'stridehub_orders',
      'Đơn hàng',
      description: 'Thông báo về trạng thái đơn hàng',
      importance: Importance.high,
    );

    const promotionChannel = AndroidNotificationChannel(
      'stridehub_promotions',
      'Khuyến mãi',
      description: 'Thông báo khuyến mãi và ưu đãi',
      importance: Importance.defaultImportance,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(promotionChannel);
  }

  /// Initialize Firebase Cloud Messaging
  Future<void> _initializeFCM() async {
    // Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      debugPrint('FCM permission not granted');
      return;
    }

    // Get FCM token
    _fcmToken = await _messaging.getToken();
    debugPrint('FCM Token: $_fcmToken');

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((token) {
      _fcmToken = token;
      debugPrint('FCM Token refreshed: $token');
      // Update token in user's document if user is logged in
      _updateUserFCMToken(token);
    });
  }

  /// Setup message handlers
  Future<void> _setupMessageHandlers() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Handle notification tap when app is terminated
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  /// Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Foreground message: ${message.messageId}');
    
    // Save notification to Firestore
    await _saveNotificationToFirestore(message);

    // Show local notification
    await _showLocalNotification(message);
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.messageId}');
    
    final data = message.data;
    final type = data['type'];
    
    switch (type) {
      case 'order_update':
        // Navigate to order detail
        _navigateToOrderDetail(data['orderId']);
        break;
      case 'promotion':
        // Navigate to promotion detail
        _navigateToPromotion(data['promotionId']);
        break;
      case 'general':
        // Navigate to notifications screen
        _navigateToNotifications();
        break;
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final data = message.data;
    final type = data['type'] ?? 'general';

    String channelId;
    switch (type) {
      case 'order_update':
        channelId = 'stridehub_orders';
        break;
      case 'promotion':
        channelId = 'stridehub_promotions';
        break;
      default:
        channelId = 'stridehub_orders';
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      type == 'order_update' ? 'Đơn hàng' : 'Khuyến mãi',
      channelDescription: type == 'order_update' 
          ? 'Thông báo về trạng thái đơn hàng'
          : 'Thông báo khuyến mãi và ưu đãi',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(data),
    );
  }

  /// Handle local notification tap
  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      final type = data['type'];
      
      switch (type) {
        case 'order_update':
          _navigateToOrderDetail(data['orderId']);
          break;
        case 'promotion':
          _navigateToPromotion(data['promotionId']);
          break;
        default:
          _navigateToNotifications();
      }
    }
  }

  /// Save notification to Firestore
  Future<void> _saveNotificationToFirestore(RemoteMessage message) async {
    try {
      final notification = app_notification.AppNotification(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        type: message.data['type'] ?? 'general',
        userId: message.data['userId'],
        targetAudience: message.data['targetAudience'] ?? 'specific',
        data: message.data,
        isRead: false,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toFirestore());
    } catch (e) {
      debugPrint('Error saving notification to Firestore: $e');
    }
  }

  /// Send notification to specific user
  Future<bool> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      // Get user's FCM token
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      final userData = userDoc.data()!;
      final fcmToken = userData['fcmToken'] as String?;
      if (fcmToken == null) return false;

      // Send FCM message
      await _sendFCMMessage(
        token: fcmToken,
        title: title,
        body: body,
        data: {
          'type': type,
          'userId': userId,
          'targetAudience': 'specific',
          ...?data,
        },
      );

      // Save to Firestore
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

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toFirestore());

      return true;
    } catch (e) {
      debugPrint('Error sending notification to user: $e');
      return false;
    }
  }

  /// Send notification to all users
  Future<bool> sendNotificationToAll({
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      // Send to topic (all users should subscribe to 'all_users' topic)
      await _sendFCMMessage(
        topic: 'all_users',
        title: title,
        body: body,
        data: {
          'type': type,
          'targetAudience': 'all',
          ...?data,
        },
      );

      // Save to Firestore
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

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toFirestore());

      return true;
    } catch (e) {
      debugPrint('Error sending notification to all: $e');
      return false;
    }
  }

  /// Send notification to topic
  Future<bool> sendNotificationToTopic({
    required String topic,
    required String title,
    required String body,
    String type = 'general',
    Map<String, String>? data,
  }) async {
    try {
      // Send to topic
      await _sendFCMMessage(
        topic: topic,
        title: title,
        body: body,
        data: {
          'type': type,
          'targetAudience': topic,
          ...?data,
        },
      );

      // Save to Firestore
      final notification = app_notification.AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        targetAudience: topic,
        data: data ?? {},
        isRead: false,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toFirestore());

      return true;
    } catch (e) {
      debugPrint('Error sending notification to topic: $e');
      return false;
    }
  }

  /// Send FCM message
  Future<void> _sendFCMMessage({
    String? token,
    String? topic,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    // In a real app, this would use Firebase Admin SDK on the backend
    // For demo purposes, we'll just log the action
    debugPrint('Sending FCM message:');
    debugPrint('Token: $token');
    debugPrint('Topic: $topic');
    debugPrint('Title: $title');
    debugPrint('Body: $body');
    debugPrint('Data: $data');
  }

  /// Update user's FCM token
  Future<void> _updateUserFCMToken(String token) async {
    // This would be called when user logs in
    // For now, we'll just store it for demo
    debugPrint('Updating user FCM token: $token');
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic $topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic $topic: $e');
    }
  }

  /// Get user notifications from Firestore
  Future<List<app_notification.AppNotification>> getUserNotifications(String userId) async {
    try {
      // Get notifications for specific user AND notifications for all users
      final futures = await Future.wait([
        // Notifications sent specifically to this user
        _firestore
            .collection('notifications')
            .where('userId', isEqualTo: userId)
            .limit(25)
            .get(),
        // Notifications sent to all users (targetAudience = 'all')
        _firestore
            .collection('notifications')
            .where('targetAudience', isEqualTo: 'all')
            .limit(25)
            .get(),
      ]);

      final specificNotifications = futures[0].docs
          .map((doc) => app_notification.AppNotification.fromFirestore(doc))
          .toList();
      
      final allUserNotifications = futures[1].docs
          .map((doc) => app_notification.AppNotification.fromFirestore(doc))
          .toList();

      // Combine both lists and remove duplicates
      final allNotifications = <String, app_notification.AppNotification>{};
      
      for (final notification in specificNotifications) {
        allNotifications[notification.id] = notification;
      }
      
      for (final notification in allUserNotifications) {
        allNotifications[notification.id] = notification;
      }
      
      final notifications = allNotifications.values.toList();
      
      // Sort manually by createdAt descending
      notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return notifications;
    } catch (e) {
      debugPrint('Error getting user notifications: $e');
      // Return empty list instead of demo data
      return [];
    }
  }

  /// Get user notifications stream (for real-time updates)
  Stream<List<app_notification.AppNotification>> getUserNotificationsStream(String userId) {
    // For simplicity, we'll use Future-based approach since combining streams is complex
    // In a production app, you might want to implement proper stream combining
    return Stream.periodic(const Duration(seconds: 30))
        .asyncMap((_) => getUserNotifications(userId))
        .handleError((error) {
      debugPrint('Error in notifications stream: $error');
      return <app_notification.AppNotification>[];
    });
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  /// Navigation helpers
  void _navigateToOrderDetail(String? orderId) {
    debugPrint('Navigate to order detail: $orderId');
    // Implementation would depend on navigation system
  }

  void _navigateToPromotion(String? promotionId) {
    debugPrint('Navigate to promotion: $promotionId');
    // Implementation would depend on navigation system
  }

  void _navigateToNotifications() {
    debugPrint('Navigate to notifications screen');
    // Implementation would depend on navigation system
  }

  /// Send order status notification
  Future<void> sendOrderStatusNotification({
    required String userId,
    required String orderId,
    required String orderStatus,
    required String customerName,
  }) async {
    String title;
    String body;

    switch (orderStatus) {
      case 'confirmed':
        title = 'Đơn hàng đã được xác nhận';
        body = 'Đơn hàng #$orderId của bạn đã được xác nhận và đang được chuẩn bị.';
        break;
      case 'shipping':
        title = 'Đơn hàng đang được giao';
        body = 'Đơn hàng #$orderId của bạn đang trên đường giao tới bạn.';
        break;
      case 'delivered':
        title = 'Đơn hàng đã được giao';
        body = 'Đơn hàng #$orderId đã được giao thành công. Cảm ơn bạn đã mua hàng!';
        break;
      case 'cancelled':
        title = 'Đơn hàng đã bị hủy';
        body = 'Đơn hàng #$orderId đã bị hủy. Vui lòng liên hệ chúng tôi nếu có thắc mắc.';
        break;
      default:
        return;
    }

    await sendNotificationToUser(
      userId: userId,
      title: title,
      body: body,
      type: 'order_update',
      data: {
        'orderId': orderId,
        'orderStatus': orderStatus,
      },
    );
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message: ${message.messageId}');
  // Handle background message
}