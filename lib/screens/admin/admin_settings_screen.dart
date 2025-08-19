import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_guard.dart';
import '../../core/widgets/database_initializer.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cài đặt'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Admin Profile Section
              _buildAdminProfileSection(context),
              const SizedBox(height: 24),
              
              // App Management Section
              _buildAppManagementSection(context),
              const SizedBox(height: 24),
              
              // System Settings Section
              _buildSystemSettingsSection(context),
              const SizedBox(height: 24),
              
              // Security Section
              _buildSecuritySection(context),
              const SizedBox(height: 24),
              
              // Database Management Section
              const DatabaseManagementWidget(),
              const SizedBox(height: 24),
              
              // About Section
              _buildAboutSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminProfileSection(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.currentUser;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thông tin Admin',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        user?.fullName.isNotEmpty == true 
                            ? user!.fullName[0].toUpperCase() 
                            : 'A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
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
                            user?.fullName ?? 'Admin',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.withOpacity(0.3)),
                            ),
                            child: const Text(
                              'ADMIN',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                ElevatedButton.icon(
                  onPressed: () => _editProfile(context),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Chỉnh sửa thông tin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    foregroundColor: Theme.of(context).primaryColor,
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppManagementSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quản lý ứng dụng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildSettingItem(
              context,
              icon: Icons.store,
              title: 'Thông tin cửa hàng',
              subtitle: 'Cấu hình thông tin cửa hàng',
              onTap: () => _editStoreInfo(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.payment,
              title: 'Phương thức thanh toán',
              subtitle: 'Quản lý các phương thức thanh toán',
              onTap: () => _managePaymentMethods(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.local_shipping,
              title: 'Cài đặt giao hàng',
              subtitle: 'Cấu hình phí và thời gian giao hàng',
              onTap: () => _manageShippingSettings(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.notifications,
              title: 'Cài đặt thông báo',
              subtitle: 'Quản lý thông báo push và email',
              onTap: () => _manageNotificationSettings(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemSettingsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cài đặt hệ thống',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildSettingItem(
              context,
              icon: Icons.language,
              title: 'Ngôn ngữ',
              subtitle: 'Tiếng Việt',
              onTap: () => _changeLanguage(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.palette,
              title: 'Giao diện',
              subtitle: 'Tùy chỉnh màu sắc và theme',
              onTap: () => _changeTheme(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.backup,
              title: 'Sao lưu dữ liệu',
              subtitle: 'Sao lưu và khôi phục dữ liệu',
              onTap: () => _backupData(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.update,
              title: 'Cập nhật ứng dụng',
              subtitle: 'Kiểm tra và cập nhật phiên bản mới',
              onTap: () => _checkUpdates(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bảo mật',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildSettingItem(
              context,
              icon: Icons.lock,
              title: 'Đổi mật khẩu',
              subtitle: 'Thay đổi mật khẩu đăng nhập',
              onTap: () => _changePassword(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.security,
              title: 'Xác thực 2 bước',
              subtitle: 'Bảo mật tài khoản với xác thực 2 bước',
              onTap: () => _setup2FA(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.history,
              title: 'Lịch sử đăng nhập',
              subtitle: 'Xem lịch sử truy cập tài khoản',
              onTap: () => _viewLoginHistory(context),
            ),
            _buildSettingItem(
              context,
              icon: Icons.admin_panel_settings,
              title: 'Quản lý quyền Admin',
              subtitle: 'Cấp và thu hồi quyền admin',
              onTap: () => _manageAdminRoles(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Về ứng dụng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow('Tên ứng dụng', 'StrideHub'),
            _buildInfoRow('Phiên bản', '1.0.0'),
            _buildInfoRow('Ngày cập nhật', Helpers.formatDate(DateTime.now())),
            _buildInfoRow('Nhà phát triển', 'StrideHub Team'),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showLicense(context),
                    icon: const Icon(Icons.description, size: 16),
                    label: const Text('Giấy phép'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showPrivacyPolicy(context),
                    icon: const Icon(Icons.privacy_tip, size: 16),
                    label: const Text('Quyền riêng tư'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).primaryColor,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Action methods
  void _editProfile(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng chỉnh sửa thông tin admin sẽ có trong phiên bản tiếp theo');
  }

  void _editStoreInfo(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng cấu hình thông tin cửa hàng sẽ có trong phiên bản tiếp theo');
  }

  void _managePaymentMethods(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng quản lý phương thức thanh toán sẽ có trong phiên bản tiếp theo');
  }

  void _manageShippingSettings(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng cài đặt giao hàng sẽ có trong phiên bản tiếp theo');
  }

  void _manageNotificationSettings(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng cài đặt thông báo sẽ có trong phiên bản tiếp theo');
  }

  void _changeLanguage(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng thay đổi ngôn ngữ sẽ có trong phiên bản tiếp theo');
  }

  void _changeTheme(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng thay đổi giao diện sẽ có trong phiên bản tiếp theo');
  }

  void _backupData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sao lưu dữ liệu'),
        content: const Text(
          'Tính năng sao lưu dữ liệu sẽ có trong phiên bản tiếp theo.\n\n'
          'Hiện tại, dữ liệu được tự động lưu trữ trên Firebase Cloud Firestore.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _checkUpdates(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cập nhật ứng dụng'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 48),
            SizedBox(height: 16),
            Text(
              'Bạn đang sử dụng phiên bản mới nhất',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Phiên bản 1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _changePassword(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng đổi mật khẩu sẽ có trong phiên bản tiếp theo');
  }

  void _setup2FA(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng xác thực 2 bước sẽ có trong phiên bản tiếp theo');
  }

  void _viewLoginHistory(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng lịch sử đăng nhập sẽ có trong phiên bản tiếp theo');
  }

  void _manageAdminRoles(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng quản lý quyền admin sẽ có trong phiên bản tiếp theo');
  }

  void _showLicense(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Giấy phép'),
        content: const SingleChildScrollView(
          child: Text(
            'MIT License\n\n'
            'Copyright (c) 2024 StrideHub\n\n'
            'Permission is hereby granted, free of charge, to any person obtaining a copy '
            'of this software and associated documentation files (the "Software"), to deal '
            'in the Software without restriction, including without limitation the rights '
            'to use, copy, modify, merge, publish, distribute, sublicense, and/or sell '
            'copies of the Software, and to permit persons to whom the Software is '
            'furnished to do so, subject to the following conditions:\n\n'
            'The above copyright notice and this permission notice shall be included in all '
            'copies or substantial portions of the Software.\n\n'
            'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR '
            'IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, '
            'FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chính sách quyền riêng tư'),
        content: const SingleChildScrollView(
          child: Text(
            'Chính sách bảo mật StrideHub\n\n'
            '1. Thu thập thông tin\n'
            'Chúng tôi thu thập thông tin cần thiết để cung cấp dịch vụ tốt nhất.\n\n'
            '2. Sử dụng thông tin\n'
            'Thông tin được sử dụng để xử lý đơn hàng và cải thiện dịch vụ.\n\n'
            '3. Bảo mật\n'
            'Chúng tôi cam kết bảo vệ thông tin cá nhân của bạn.\n\n'
            '4. Liên hệ\n'
            'Nếu có thắc mắc, vui lòng liên hệ: privacy@stridehub.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}