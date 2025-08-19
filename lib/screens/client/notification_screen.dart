import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/notification_provider.dart';
import '../../services/auth_provider.dart';
import '../../models/notification.dart' as app_notification;
import '../../core/utils/helpers.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Load notifications when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        notificationProvider.loadUserNotifications(authProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _markAllAsRead,
            icon: const Icon(Icons.done_all),
            tooltip: 'Đánh dấu tất cả đã đọc',
          ),
        ],
      ),
      body: Consumer2<NotificationProvider, AuthProvider>(
        builder: (context, notificationProvider, authProvider, child) {
          if (notificationProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final notifications = notificationProvider.userNotifications;

          if (notifications.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => _refreshNotifications(authProvider.currentUser?.id),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _buildNotificationCard(notification, notificationProvider);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF06B6D4).withOpacity(0.1),
                  const Color(0xFF3B82F6).withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 60,
              color: const Color(0xFF06B6D4),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Chưa có thông báo',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Các thông báo mới sẽ hiển thị ở đây',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF06B6D4).withOpacity(0.1),
                  const Color(0xFF3B82F6).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: const Color(0xFF06B6D4).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: const Color(0xFF06B6D4),
                ),
                const SizedBox(width: 8),
                Text(
                  'Kéo xuống để làm mới',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF06B6D4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    app_notification.AppNotification notification,
    NotificationProvider notificationProvider,
  ) {
    final isUnread = !notification.isRead;
    final notificationColor = _getNotificationColor(notification.type);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: isUnread ? LinearGradient(
          colors: [
            notificationColor.withOpacity(0.05),
            notificationColor.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ) : null,
        color: isUnread ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isUnread ? notificationColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: isUnread ? Border.all(
          color: notificationColor.withOpacity(0.2),
          width: 1,
        ) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleNotificationTap(notification, notificationProvider),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with icon, title, and timestamp
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Notification type icon with gradient
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            notificationColor,
                            notificationColor.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: notificationColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getNotificationIcon(notification.type),
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Title and content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 18,
                                    color: isUnread ? Colors.black87 : Colors.grey[800],
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              if (isUnread)
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [notificationColor, notificationColor.withOpacity(0.8)],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: notificationColor.withOpacity(0.4),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          
                          Text(
                            notification.body,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Footer with timestamp and type badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            notificationColor.withOpacity(0.1),
                            notificationColor.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: notificationColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getNotificationIcon(notification.type),
                            size: 14,
                            color: notificationColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getNotificationTypeLabel(notification.type),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: notificationColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            Helpers.formatDateTime(notification.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'order_update':
        return Icons.shopping_bag;
      case 'promotion':
        return Icons.local_offer;
      case 'system':
        return Icons.settings;
      case 'welcome':
        return Icons.celebration;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'order_update':
        return const Color(0xFF10B981); // Emerald green
      case 'promotion':
        return const Color(0xFFF59E0B); // Amber orange
      case 'system':
        return const Color(0xFF3B82F6); // Blue
      case 'welcome':
        return const Color(0xFF8B5CF6); // Violet purple
      case 'general':
        return const Color(0xFF06B6D4); // Cyan
      default:
        return const Color(0xFF6366F1); // Indigo instead of grey
    }
  }

  String _getNotificationTypeLabel(String type) {
    switch (type) {
      case 'order_update':
        return 'Đơn hàng';
      case 'promotion':
        return 'Khuyến mãi';
      case 'system':
        return 'Hệ thống';
      case 'welcome':
        return 'Chào mừng';
      default:
        return 'Thông báo';
    }
  }

  void _handleNotificationTap(
    app_notification.AppNotification notification,
    NotificationProvider notificationProvider,
  ) {
    // Mark as read if not already read
    if (!notification.isRead) {
      notificationProvider.markNotificationAsRead(notification.id);
    }

    // Handle navigation based on notification type and data
    if (notification.data != null && notification.data!.isNotEmpty) {
      final data = notification.data!;
      
      // Handle order-related notifications
      if (notification.type == 'order_update' && data.containsKey('orderId')) {
        Navigator.of(context).pushNamed(
          '/order-detail',
          arguments: data['orderId'],
        );
      }
      // Handle product-related notifications
      else if (data.containsKey('productId')) {
        Navigator.of(context).pushNamed(
          '/product-detail',
          arguments: data['productId'],
        );
      }
      // Handle other navigation cases
      else if (data.containsKey('route')) {
        Navigator.of(context).pushNamed(data['route']);
      }
    }
  }

  Future<void> _refreshNotifications(String? userId) async {
    if (userId != null) {
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider.loadUserNotifications(userId);
    }
  }

  void _markAllAsRead() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    
    if (authProvider.currentUser == null) return;

    final unreadNotifications = notificationProvider.userNotifications
        .where((notification) => !notification.isRead)
        .toList();

    if (unreadNotifications.isEmpty) {
      Helpers.showSnackBar(context, 'Tất cả thông báo đã được đọc');
      return;
    }

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(strokeWidth: 2),
            SizedBox(width: 16),
            Text('Đang cập nhật...'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      // Mark all as read
      for (final notification in unreadNotifications) {
        await notificationProvider.markNotificationAsRead(notification.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Helpers.showSnackBar(
          context,
          'Đã đánh dấu ${unreadNotifications.length} thông báo là đã đọc',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Helpers.showSnackBar(
          context,
          'Có lỗi xảy ra khi cập nhật thông báo',
          isError: true,
        );
      }
    }
  }
}