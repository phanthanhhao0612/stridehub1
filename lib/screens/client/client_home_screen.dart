import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import 'ai_chatbot_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CartScreen(),
    const WishlistScreen(),
    const OrderHistoryScreen(),
    const AIChatbotScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _currentIndex,
            selectedItemColor: const Color(0xFF667eea),
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: [
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.home_outlined, Icons.home, 0),
                label: 'Trang chủ',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.shopping_cart_outlined, Icons.shopping_cart, 1),
                label: 'Giỏ hàng',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.favorite_outline, Icons.favorite, 2),
                label: 'Yêu thích',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.receipt_long_outlined, Icons.receipt_long, 3),
                label: 'Đơn hàng',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.smart_toy_outlined, Icons.smart_toy, 4),
                label: 'Trợ lý AI',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.person_outline, Icons.person, 5),
                label: 'Tài khoản',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData inactiveIcon, IconData activeIcon, int index) {
    final isActive = _currentIndex == index;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: isActive ? const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isActive ? activeIcon : inactiveIcon,
        color: isActive ? Colors.white : Colors.grey[600],
        size: 24,
      ),
    );
  }
}