import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/widgets/database_initializer.dart';
import 'services/auth_provider.dart';
import 'services/cart_provider.dart';
import 'services/product_provider.dart';
import 'services/category_provider.dart';
import 'services/wishlist_provider.dart';
import 'services/order_provider.dart';
import 'services/user_provider.dart';
import 'services/notification_provider.dart';
import 'services/review_service.dart';
import 'screens/shared/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // For development: continue without Firebase if initialization fails
    debugPrint('Firebase initialization failed: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()..loadCartFromStorage()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProxyProvider<ProductProvider, CategoryProvider>(
          create: (_) => CategoryProvider(),
          update: (_, productProvider, previous) => 
              previous ?? CategoryProvider(productProvider: productProvider),
        ),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ReviewService()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        home: const DatabaseInitializer(
          child: AuthWrapper(),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
