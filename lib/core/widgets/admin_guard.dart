import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';

/// Widget that protects admin-only screens and functionality.
/// Displays an unauthorized access screen if the current user is not an admin.
class AdminGuard extends StatelessWidget {
  final Widget child;
  final String? unauthorizedMessage;
  final VoidCallback? onUnauthorized;

  const AdminGuard({
    super.key,
    required this.child,
    this.unauthorizedMessage,
    this.onUnauthorized,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Check if user is authenticated and is an admin
        if (!authProvider.isLoggedIn) {
          return _buildUnauthorizedScreen(
            context,
            'Vui lòng đăng nhập để tiếp tục',
            Icons.login,
          );
        }

        if (!authProvider.isAdmin) {
          if (onUnauthorized != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              onUnauthorized!();
            });
          }
          
          return _buildUnauthorizedScreen(
            context,
            unauthorizedMessage ?? 'Bạn không có quyền truy cập tính năng này',
            Icons.admin_panel_settings_outlined,
          );
        }

        // User is authenticated and is an admin, show the protected content
        return child;
      },
    );
  }

  Widget _buildUnauthorizedScreen(
    BuildContext context,
    String message,
    IconData icon,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Không có quyền truy cập'),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              Text(
                'Không có quyền truy cập',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[700],
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate back or to login
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    // If we can't pop, force sign out and go to login
                    Provider.of<AuthProvider>(context, listen: false).signOut();
                  }
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Quay lại'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mixin that provides admin role verification utilities
mixin AdminRoleVerification {
  /// Checks if the current user has admin privileges
  bool isUserAdmin(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isLoggedIn && authProvider.isAdmin;
  }

  /// Shows an unauthorized access dialog
  void showUnauthorizedDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Colors.orange,
          size: 40,
        ),
        title: const Text('Không có quyền truy cập'),
        content: Text(
          message ?? 'Bạn không có quyền thực hiện hành động này. Chỉ admin mới có thể truy cập tính năng này.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  /// Executes a function only if user is admin, otherwise shows unauthorized dialog
  void executeIfAdmin(
    BuildContext context,
    VoidCallback action, {
    String? unauthorizedMessage,
  }) {
    if (isUserAdmin(context)) {
      action();
    } else {
      showUnauthorizedDialog(context, message: unauthorizedMessage);
    }
  }
}

/// Widget that conditionally shows content based on admin role
class AdminOnlyWidget extends StatelessWidget {
  final Widget child;
  final Widget? fallback;
  final bool showFallbackForNonAdmin;

  const AdminOnlyWidget({
    super.key,
    required this.child,
    this.fallback,
    this.showFallbackForNonAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoggedIn && authProvider.isAdmin) {
          return child;
        }

        if (showFallbackForNonAdmin && fallback != null) {
          return fallback!;
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// Extension to easily check admin role from BuildContext
extension AdminRoleExtension on BuildContext {
  bool get isUserAdmin {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.isLoggedIn && authProvider.isAdmin;
  }

  bool get isUserClient {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.isLoggedIn && authProvider.isClient;
  }
}