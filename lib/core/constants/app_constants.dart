class AppConstants {
  static const String appName = 'StrideHub';
  static const String appVersion = '1.0.0';
  
  // API Keys
  static const String imgbbApiKey = 'e64a49ca517de7491f78d8edf586515a';
  static const String imgbbUploadUrl = 'https://api.imgbb.com/1/upload';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String ordersCollection = 'orders';
  static const String wishlistCollection = 'wishlist';
  
  // Shared Preferences Keys
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';
  static const String cartItemsKey = 'cart_items';
  static const String isFirstTimeKey = 'is_first_time';
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxImageSize = 32 * 1024 * 1024; // 32MB
  
  // Pagination
  static const int productsPerPage = 20;
  static const int ordersPerPage = 10;
  
  // Shoe sizes (Vietnam)
  static const List<double> shoeSizes = [
    35, 35.5, 36, 36.5, 37, 37.5, 38, 38.5, 39, 39.5,
    40, 40.5, 41, 41.5, 42, 42.5, 43, 43.5, 44, 44.5, 45
  ];
  
  // Common colors
  static const List<String> commonColors = [
    'Trắng', 'Đen', 'Xám', 'Đỏ', 'Xanh dương', 'Xanh lá',
    'Vàng', 'Hồng', 'Tím', 'Nâu', 'Cam', 'Be'
  ];
  
  // Error Messages
  static const String networkError = 'Lỗi kết nối mạng';
  static const String unknownError = 'Đã xảy ra lỗi không xác định';
  static const String authError = 'Lỗi xác thực';
  static const String permissionDenied = 'Không có quyền truy cập';
}