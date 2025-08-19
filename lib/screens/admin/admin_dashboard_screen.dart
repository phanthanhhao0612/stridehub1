import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/product_provider.dart';
import '../../services/order_provider.dart';
import '../../services/user_provider.dart';
import '../../models/order.dart' as app_order;
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_guard.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load all data for statistics
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
      Provider.of<OrderProvider>(context, listen: false).loadAllOrders();
      Provider.of<UserProvider>(context, listen: false).loadAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshData,
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Welcome Section
                _buildWelcomeSection(),
                
                // Quick Stats
                _buildQuickStatsSection(),
                
                // Charts and Analytics
                _buildAnalyticsSection(),
                
                // Recent Activities
                _buildRecentActivitiesSection(),
                
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chào mừng trở lại!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Theo dõi hoạt động kinh doanh của bạn',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Cập nhật: ${Helpers.formatDateTime(DateTime.now())}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsSection() {
    return Consumer3<ProductProvider, OrderProvider, UserProvider>(
      builder: (context, productProvider, orderProvider, userProvider, child) {
        // Calculate statistics
        final totalProducts = productProvider.products.length;
        final totalOrders = orderProvider.orders.length;
        final totalUsers = userProvider.users.length;
        final totalRevenue = orderProvider.orders
            .where((order) => order.status != app_order.OrderStatus.cancelled)
            .fold<double>(0, (sum, order) => sum + order.total);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tổng quan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // First row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Sản phẩm',
                      value: totalProducts.toString(),
                      icon: Icons.inventory,
                      color: Colors.blue,
                      trend: '+12%',
                      trendUp: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Đơn hàng',
                      value: totalOrders.toString(),
                      icon: Icons.shopping_cart,
                      color: Colors.orange,
                      trend: '+8%',
                      trendUp: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Second row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Người dùng',
                      value: totalUsers.toString(),
                      icon: Icons.people,
                      color: Colors.green,
                      trend: '+5%',
                      trendUp: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Doanh thu',
                      value: Helpers.formatPriceShort(totalRevenue),
                      icon: Icons.attach_money,
                      color: Colors.purple,
                      trend: '+15%',
                      trendUp: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? trend,
    bool trendUp = true,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                if (trend != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: trendUp ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          trendUp ? Icons.trending_up : Icons.trending_down,
                          size: 12,
                          color: trendUp ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          trend,
                          style: TextStyle(
                            fontSize: 10,
                            color: trendUp ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsSection() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phân tích',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Order Status Chart
              _buildOrderStatusChart(orderProvider.orders),
              const SizedBox(height: 16),
              
              // Revenue Chart (placeholder)
              _buildRevenueChart(orderProvider.orders),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderStatusChart(List<app_order.Order> orders) {
    final statusCounts = <app_order.OrderStatus, int>{};
    for (final status in app_order.OrderStatus.values) {
      statusCounts[status] = orders.where((order) => order.status == status).length;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trạng thái đơn hàng',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ...statusCounts.entries.map((entry) {
              final status = entry.key;
              final count = entry.value;
              final percentage = orders.isNotEmpty ? (count / orders.length * 100) : 0.0;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _getStatusColor(status),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(_getStatusText(status)),
                          ],
                        ),
                        Text(
                          '$count (${percentage.toStringAsFixed(1)}%)',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: orders.isNotEmpty ? count / orders.length : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(_getStatusColor(status)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(List<app_order.Order> orders) {
    // Simple revenue by month (last 6 months)
    final now = DateTime.now();
    final monthlyRevenue = <String, double>{};
    
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthKey = '${month.month}/${month.year}';
      monthlyRevenue[monthKey] = 0;
    }
    
    for (final order in orders) {
      final monthKey = '${order.createdAt.month}/${order.createdAt.year}';
      if (monthlyRevenue.containsKey(monthKey) && order.status != app_order.OrderStatus.cancelled) {
        monthlyRevenue[monthKey] = monthlyRevenue[monthKey]! + order.total;
      }
    }

    final maxRevenue = monthlyRevenue.values.isEmpty ? 1.0 : monthlyRevenue.values.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Doanh thu 6 tháng gần đây',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: monthlyRevenue.entries.map((entry) {
                  final height = maxRevenue > 0 ? (entry.value / maxRevenue * 150) : 0.0;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            Helpers.formatPriceShort(entry.value),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            height: height,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.key,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesSection() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final recentOrders = orderProvider.orders
            .where((order) => DateTime.now().difference(order.createdAt).inDays <= 7)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hoạt động gần đây',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to orders screen
                    },
                    child: const Text('Xem tất cả'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              Card(
                child: recentOrders.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.inbox, size: 48, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Không có hoạt động gần đây',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        children: recentOrders.take(5).map((order) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getStatusColor(order.status).withOpacity(0.1),
                              child: Icon(
                                Icons.shopping_bag,
                                color: _getStatusColor(order.status),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              'Đơn hàng #${order.id.substring(0, 8)}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${order.customerName} - ${_getStatusText(order.status)}',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  Helpers.formatPrice(order.total),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                Text(
                                  Helpers.formatRelativeTime(order.createdAt),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(app_order.OrderStatus status) {
    switch (status) {
      case app_order.OrderStatus.pending:
        return Colors.orange;
      case app_order.OrderStatus.confirmed:
        return Colors.blue;
      case app_order.OrderStatus.shipping:
        return Colors.purple;
      case app_order.OrderStatus.delivered:
        return Colors.green;
      case app_order.OrderStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStatusText(app_order.OrderStatus status) {
    switch (status) {
      case app_order.OrderStatus.pending:
        return 'Chờ xác nhận';
      case app_order.OrderStatus.confirmed:
        return 'Đã xác nhận';
      case app_order.OrderStatus.shipping:
        return 'Đang giao';
      case app_order.OrderStatus.delivered:
        return 'Đã giao';
      case app_order.OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }

  Future<void> _refreshData() async {
    await Future.wait([
      Provider.of<ProductProvider>(context, listen: false).loadProducts(),
      Provider.of<OrderProvider>(context, listen: false).loadAllOrders(),
      Provider.of<UserProvider>(context, listen: false).loadAllUsers(),
    ]);
  }
}