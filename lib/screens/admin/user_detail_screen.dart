import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/user_provider.dart';
import '../../services/order_provider.dart';
import '../../models/user.dart';
import '../../models/order.dart' as app_order;
import '../../core/utils/helpers.dart';
import 'admin_order_detail_screen.dart';

class UserDetailScreen extends StatefulWidget {
  final String userId;

  const UserDetailScreen({
    super.key,
    required this.userId,
  });

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Load all orders to get user's orders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).loadAllOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết người dùng'),
        elevation: 0,
      ),
      body: Consumer2<UserProvider, OrderProvider>(
        builder: (context, userProvider, orderProvider, child) {
          final user = userProvider.getUserById(widget.userId);
          
          if (user == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Không tìm thấy người dùng',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Get user's orders
          final userOrders = orderProvider.orders.where((order) => order.userId == user.id).toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                // User Info Card
                _buildUserInfoCard(user, userProvider),
                
                // User Statistics Card
                _buildUserStatsCard(user, userOrders),
                
                // Order History Card
                _buildOrderHistoryCard(userOrders),
                
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserInfoCard(AppUser user, UserProvider userProvider) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar and basic info
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: user.isActive 
                      ? Theme.of(context).primaryColor
                      : Colors.grey,
                  child: Text(
                    user.fullName.isNotEmpty 
                        ? user.fullName[0].toUpperCase() 
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildRoleChip(user.role),
                          const SizedBox(width: 8),
                          _buildStatusChip(user.isActive),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            // Detailed info
            _buildInfoRow(Icons.phone, 'Số điện thoại', user.phone ?? 'Chưa cập nhật'),
            _buildInfoRow(Icons.location_on, 'Địa chỉ', user.address ?? 'Chưa cập nhật'),
            _buildInfoRow(Icons.calendar_today, 'Ngày tham gia', Helpers.formatDate(user.createdAt)),
            _buildInfoRow(Icons.update, 'Cập nhật gần nhất', Helpers.formatDateTime(user.updatedAt)),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRoleChangeDialog(user, userProvider),
                    icon: const Icon(Icons.admin_panel_settings, size: 16),
                    label: const Text('Đổi vai trò'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _toggleUserStatus(user.id, userProvider),
                    icon: Icon(
                      user.isActive ? Icons.block : Icons.check_circle,
                      size: 16,
                    ),
                    label: Text(user.isActive ? 'Khóa TK' : 'Mở khóa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: user.isActive ? Colors.red : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserStatsCard(AppUser user, List<app_order.Order> userOrders) {
    final totalOrders = userOrders.length;
    final completedOrders = userOrders.where((order) => order.status == app_order.OrderStatus.delivered).length;
    final totalSpent = userOrders
        .where((order) => order.status != app_order.OrderStatus.cancelled)
        .fold<double>(0, (sum, order) => sum + order.total);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thống kê',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Tổng đơn hàng',
                    totalOrders.toString(),
                    Icons.shopping_bag,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatItem(
                    'Hoàn thành',
                    completedOrders.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatItem(
                    'Tổng chi tiêu',
                    Helpers.formatPrice(totalSpent),
                    Icons.attach_money,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderHistoryCard(List<app_order.Order> userOrders) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lịch sử đơn hàng',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${userOrders.length} đơn hàng',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (userOrders.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chưa có đơn hàng nào',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...userOrders.take(5).map((order) => _buildOrderItem(order)),
              
            if (userOrders.length > 5)
              Center(
                child: TextButton(
                  onPressed: () {
                    // TODO: Navigate to full order history
                  },
                  child: Text('Xem tất cả ${userOrders.length} đơn hàng'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(app_order.Order order) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AdminOrderDetailScreen(orderId: order.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đơn hàng #${order.id.length > 10 ? order.id.substring(0, 10) : order.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Helpers.formatDateTime(order.createdAt),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildOrderStatusChip(order.status),
                const SizedBox(height: 4),
                Text(
                  Helpers.formatPrice(order.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChip(UserRole role) {
    final isAdmin = role == UserRole.admin;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin 
            ? Colors.purple.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAdmin ? 'Admin' : 'Khách hàng',
        style: TextStyle(
          color: isAdmin ? Colors.purple : Colors.blue,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStatusChip(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive 
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Hoạt động' : 'Bị khóa',
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOrderStatusChip(app_order.OrderStatus status) {
    Color backgroundColor;
    Color textColor;
    String label;

    switch (status) {
      case app_order.OrderStatus.pending:
        backgroundColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        label = 'Chờ duyệt';
        break;
      case app_order.OrderStatus.confirmed:
        backgroundColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue;
        label = 'Đã duyệt';
        break;
      case app_order.OrderStatus.shipping:
        backgroundColor = Colors.purple.withOpacity(0.1);
        textColor = Colors.purple;
        label = 'Đang giao';
        break;
      case app_order.OrderStatus.delivered:
        backgroundColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        label = 'Hoàn thành';
        break;
      case app_order.OrderStatus.cancelled:
        backgroundColor = Colors.red.withOpacity(0.1);
        textColor = Colors.red;
        label = 'Đã hủy';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showRoleChangeDialog(AppUser user, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thay đổi vai trò'),
        content: Text('Bạn có muốn thay đổi vai trò của "${user.fullName}" từ ${user.role == UserRole.admin ? 'Admin' : 'Khách hàng'} thành ${user.role == UserRole.admin ? 'Khách hàng' : 'Admin'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final newRole = user.role == UserRole.admin ? UserRole.client : UserRole.admin;
              final success = await userProvider.updateUserRole(user.id, newRole);
              
              if (mounted) {
                if (success) {
                  Helpers.showSnackBar(context, 'Cập nhật vai trò thành công!');
                } else {
                  final errorMessage = userProvider.errorMessage ?? 'Không thể cập nhật vai trò';
                  Helpers.showSnackBar(context, errorMessage, isError: true);
                }
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleUserStatus(String userId, UserProvider userProvider) async {
    final success = await userProvider.toggleUserStatus(userId);
    if (mounted) {
      if (success) {
        Helpers.showSnackBar(context, 'Cập nhật trạng thái người dùng thành công!');
      } else {
        final errorMessage = userProvider.errorMessage ?? 'Không thể cập nhật trạng thái';
        Helpers.showSnackBar(context, errorMessage, isError: true);
      }
    }
  }
}