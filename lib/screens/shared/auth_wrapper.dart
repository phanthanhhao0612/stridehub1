import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/cart_provider.dart';
import '../../services/wishlist_provider.dart';
import '../../services/order_provider.dart';
import '../admin/admin_home_screen.dart';
import '../client/client_home_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading while Firebase is initializing
        if (!authProvider.isFirebaseInitialized) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang khởi tạo ứng dụng...'),
                ],
              ),
            ),
          );
        }

        // Update providers with user ID when auth state changes (scheduled after build)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final cartProvider = Provider.of<CartProvider>(context, listen: false);
          final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
          final orderProvider = Provider.of<OrderProvider>(context, listen: false);
          cartProvider.setUserId(authProvider.currentUser?.id);
          wishlistProvider.setUserId(authProvider.currentUser?.id);
          orderProvider.setUserId(authProvider.currentUser?.id);
        });

        // Show loading while checking authentication
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If not logged in, show login screen
        if (!authProvider.isLoggedIn) {
          return const LoginScreen();
        }

        // Route based on user role
        if (authProvider.isAdmin) {
          return const AdminHomeScreen();
        } else {
          return const ClientHomeScreen();
        }
      },
    );
  }
}