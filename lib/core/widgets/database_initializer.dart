import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/database_setup_service.dart';
import '../../services/auth_provider.dart';
import '../../services/debug_helper.dart';

/// Widget that handles database initialization when needed
class DatabaseInitializer extends StatefulWidget {
  final Widget child;
  final bool autoInitialize;

  const DatabaseInitializer({
    super.key,
    required this.child,
    this.autoInitialize = true,
  });

  @override
  State<DatabaseInitializer> createState() => _DatabaseInitializerState();
}

class _DatabaseInitializerState extends State<DatabaseInitializer> {
  final DatabaseSetupService _databaseSetup = DatabaseSetupService();
  bool _isInitializing = false;
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.autoInitialize) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndInitializeDatabase();
      });
    }
  }

  Future<void> _checkAndInitializeDatabase() async {
    try {
      final isInitialized = await _databaseSetup.isDatabaseInitialized();
      if (!isInitialized) {
        await _initializeDatabase();
      } else {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isInitializing = false;
      });
    }
  }

  Future<void> _initializeDatabase() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      await _databaseSetup.initializeDatabase();
      await _databaseSetup.setupAppSettings();
      
      // Fix hungvo@gmail.com admin account if needed
      await DebugHelper.fixHungVoAdminAccount();
      
      setState(() {
        _isInitialized = true;
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isInitializing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return _buildInitializingScreen();
    }

    if (_errorMessage != null) {
      return _buildErrorScreen();
    }

    return widget.child;
  }

  Widget _buildInitializingScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo or Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.storefront,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'StrideHub',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Đang khởi tạo cơ sở dữ liệu...',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              const CircularProgressIndicator(),
              const SizedBox(height: 16),

              Text(
                'Vui lòng đợi một chút',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
              const SizedBox(height: 24),

              Text(
                'Lỗi khởi tạo',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[700],
                ),
              ),
              const SizedBox(height: 16),

              Text(
                _errorMessage ?? 'Đã xảy ra lỗi không xác định',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _errorMessage = null;
                        _isInitialized = true; // Skip initialization
                      });
                    },
                    child: const Text('Bỏ qua'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _initializeDatabase,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Admin-only widget for database management
class DatabaseManagementWidget extends StatelessWidget {
  const DatabaseManagementWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isAdmin) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quản lý cơ sở dữ liệu',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _initializeDatabase(context),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Khởi tạo lại DB'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _clearDemoData(context),
                      icon: const Icon(Icons.delete_sweep, size: 16),
                      label: const Text('Xóa demo data'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _checkDatabaseStatus(context),
                      icon: const Icon(Icons.info, size: 16),
                      label: const Text('Kiểm tra trạng thái'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _fixAdminAccount(context),
                      icon: const Icon(Icons.admin_panel_settings, size: 16),
                      label: const Text('Fix Admin Account'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _initializeDatabase(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khởi tạo lại cơ sở dữ liệu'),
        content: const Text(
          'Thao tác này sẽ tạo lại toàn bộ cấu trúc database và dữ liệu demo. '
          'Bạn có chắc chắn muốn tiếp tục?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final databaseSetup = DatabaseSetupService();
        
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Đang khởi tạo...'),
              ],
            ),
          ),
        );

        await databaseSetup.initializeDatabase();
        await databaseSetup.setupAppSettings();

        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Khởi tạo cơ sở dữ liệu thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi khởi tạo: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _clearDemoData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa dữ liệu demo'),
        content: const Text(
          'Thao tác này sẽ xóa toàn bộ dữ liệu demo. '
          'Bạn có chắc chắn muốn tiếp tục?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final databaseSetup = DatabaseSetupService();
        await databaseSetup.clearDemoData();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Xóa dữ liệu demo thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi xóa dữ liệu: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _checkDatabaseStatus(BuildContext context) async {
    try {
      final databaseSetup = DatabaseSetupService();
      final isInitialized = await databaseSetup.isDatabaseInitialized();

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Trạng thái cơ sở dữ liệu'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isInitialized ? Icons.check_circle : Icons.error,
                      color: isInitialized ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isInitialized ? 'Đã khởi tạo' : 'Chưa khởi tạo',
                      style: TextStyle(
                        color: isInitialized ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!isInitialized)
                  const Text(
                    'Cơ sở dữ liệu chưa được khởi tạo. '
                    'Vui lòng chạy lệnh khởi tạo để tạo dữ liệu demo.',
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
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi kiểm tra trạng thái: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fixAdminAccount(BuildContext context) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Đang sửa tài khoản admin...'),
            ],
          ),
        ),
      );

      await DebugHelper.fixHungVoAdminAccount();
      await DebugHelper.listAllUsers();

      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sửa tài khoản admin thành công! Vui lòng đăng nhập lại.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi sửa tài khoản: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}