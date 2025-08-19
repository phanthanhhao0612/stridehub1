import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../models/user.dart';

/// Widget that shows different content based on user role
class RoleBasedWidget extends StatelessWidget {
  final Widget? adminWidget;
  final Widget? clientWidget;
  final Widget? guestWidget;
  final Widget? fallbackWidget;

  const RoleBasedWidget({
    super.key,
    this.adminWidget,
    this.clientWidget,
    this.guestWidget,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isLoggedIn) {
          return guestWidget ?? fallbackWidget ?? const SizedBox.shrink();
        }

        switch (authProvider.currentUser?.role) {
          case UserRole.admin:
            return adminWidget ?? fallbackWidget ?? const SizedBox.shrink();
          case UserRole.client:
            return clientWidget ?? fallbackWidget ?? const SizedBox.shrink();
          default:
            return fallbackWidget ?? const SizedBox.shrink();
        }
      },
    );
  }
}

/// Builder widget that provides user role context
class RoleBasedBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, UserRole? role, bool isAuthenticated) builder;

  const RoleBasedBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return builder(
          context,
          authProvider.currentUser?.role,
          authProvider.isLoggedIn,
        );
      },
    );
  }
}

/// Widget that only shows content for specific roles
class RequireRole extends StatelessWidget {
  final List<UserRole> allowedRoles;
  final Widget child;
  final Widget? fallback;
  final String? unauthorizedMessage;

  const RequireRole({
    super.key,
    required this.allowedRoles,
    required this.child,
    this.fallback,
    this.unauthorizedMessage,
  });

  /// Constructor for admin-only content
  const RequireRole.admin({
    super.key,
    required this.child,
    this.fallback,
    this.unauthorizedMessage,
  }) : allowedRoles = const [UserRole.admin];

  /// Constructor for client-only content
  const RequireRole.client({
    super.key,
    required this.child,
    this.fallback,
    this.unauthorizedMessage,
  }) : allowedRoles = const [UserRole.client];

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (!authProvider.isLoggedIn) {
          return fallback ?? const SizedBox.shrink();
        }

        final userRole = authProvider.currentUser?.role;
        if (userRole != null && allowedRoles.contains(userRole)) {
          return child;
        }

        return fallback ?? const SizedBox.shrink();
      },
    );
  }
}

/// Mixin for widgets that need role-based functionality
mixin RoleBasedMixin<T extends StatefulWidget> on State<T> {
  UserRole? get currentUserRole {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.currentUser?.role;
  }

  bool get isCurrentUserAdmin {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isAdmin;
  }

  bool get isCurrentUserClient {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isClient;
  }

  bool get isUserAuthenticated {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isLoggedIn;
  }

  void executeIfRole(UserRole role, VoidCallback callback) {
    if (currentUserRole == role) {
      callback();
    }
  }

  void executeIfAdmin(VoidCallback callback) {
    executeIfRole(UserRole.admin, callback);
  }

  void executeIfClient(VoidCallback callback) {
    executeIfRole(UserRole.client, callback);
  }
}

/// Extension for easy role checking on BuildContext
extension RoleCheckExtension on BuildContext {
  UserRole? get currentUserRole {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.currentUser?.role;
  }

  bool get isCurrentUserAdmin {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.isAdmin;
  }

  bool get isCurrentUserClient {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.isClient;
  }

  bool get isUserAuthenticated {
    final authProvider = Provider.of<AuthProvider>(this, listen: false);
    return authProvider.isLoggedIn;
  }
}