import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product.dart';
import '../../models/cart_item.dart';
import '../../models/product_review.dart';
import '../../services/cart_provider.dart';
import '../../services/wishlist_provider.dart';
import '../../services/review_service.dart';
import '../../services/auth_provider.dart';
import '../../core/utils/helpers.dart';
import 'write_review_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImageIndex = 0;
  String? _selectedColor;
  double? _selectedSize;
  int _quantity = 1;
  
  List<ProductReview> _reviews = [];
  ProductRatingSummary _ratingSummary = ProductRatingSummary.empty();
  bool _reviewsLoading = true;
  Map<String, dynamic>? _canReviewData;

  @override
  void initState() {
    super.initState();
    // Pre-select first color and size if available
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    
    _loadReviews();
    _checkCanReview();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        actions: [
          Consumer<WishlistProvider>(
            builder: (context, wishlistProvider, child) {
              final isInWishlist = wishlistProvider.isInWishlist(widget.product.id);
              return IconButton(
                onPressed: () {
                  wishlistProvider.toggleWishlist(widget.product.id);
                  final message = isInWishlist 
                      ? 'Đã xóa khỏi danh sách yêu thích'
                      : 'Đã thêm vào danh sách yêu thích';
                  Helpers.showSnackBar(context, message);
                },
                icon: Icon(
                  isInWishlist ? Icons.favorite : Icons.favorite_border,
                  color: isInWishlist ? Colors.red : null,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Images
                  _buildImageGallery(),
                  
                  // Product Info
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and Brand
                        Text(
                          widget.product.name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.product.brand,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Price
                        Text(
                          Helpers.formatPrice(widget.product.price),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Color Selection
                        if (widget.product.colors.isNotEmpty) ...[
                          Text(
                            'Màu sắc:',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildColorSelection(),
                          const SizedBox(height: 24),
                        ],
                        
                        // Size Selection
                        if (widget.product.sizes.isNotEmpty) ...[
                          Text(
                            'Kích thước:',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildSizeSelection(),
                          const SizedBox(height: 24),
                        ],
                        
                        // Quantity Selection
                        Text(
                          'Số lượng:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildQuantitySelection(),
                        const SizedBox(height: 24),
                        
                        // Description
                        Text(
                          'Mô tả sản phẩm:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.product.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        
                        // Reviews Section - only show if there are reviews
                        if (_reviews.isNotEmpty || (_canReviewData != null && _canReviewData!['canReview'] == true)) ...[
                          _buildReviewsSection(),
                          const SizedBox(height: 24),
                        ],
                        
                        // Stock Info
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: widget.product.stockQuantity > 0 
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.product.stockQuantity > 0 
                                    ? Icons.check_circle
                                    : Icons.error,
                                color: widget.product.stockQuantity > 0 
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.product.stockQuantity > 0
                                    ? 'Còn hàng (${widget.product.stockQuantity} sản phẩm)'
                                    : 'Hết hàng',
                                style: TextStyle(
                                  color: widget.product.stockQuantity > 0 
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Add to Cart Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.product.stockQuantity > 0 ? _addToCart : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    widget.product.stockQuantity > 0 
                        ? 'Thêm vào giỏ hàng'
                        : 'Hết hàng',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery() {
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: widget.product.imageUrls.isNotEmpty ? widget.product.imageUrls.length : 1,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              if (widget.product.imageUrls.isEmpty) {
                return Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_outlined, size: 64),
                );
              }
              
              return CachedNetworkImage(
                imageUrl: widget.product.imageUrls[index],
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, size: 64),
                ),
              );
            },
          ),
          
          // Image Indicators
          if (widget.product.imageUrls.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: widget.product.imageUrls.asMap().entries.map((entry) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentImageIndex == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildColorSelection() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: widget.product.colors.map((color) {
        final isSelected = _selectedColor == color;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
              border: Border.all(
                color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              color,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSizeSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.product.sizes.map((size) {
        final isSelected = _selectedSize == size;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedSize = size;
            });
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
              border: Border.all(
                color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                size.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuantitySelection() {
    return Row(
      children: [
        IconButton(
          onPressed: _quantity > 1 
              ? () {
                  setState(() {
                    _quantity--;
                  });
                }
              : null,
          icon: const Icon(Icons.remove),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _quantity.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: _quantity < widget.product.stockQuantity 
              ? () {
                  setState(() {
                    _quantity++;
                  });
                }
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Future<void> _loadReviews() async {
    final reviewService = Provider.of<ReviewService>(context, listen: false);
    
    final reviews = await reviewService.getProductReviews(widget.product.id);
    final summary = ProductRatingSummary.fromReviews(reviews);
    
    if (mounted) {
      setState(() {
        _reviews = reviews;
        _ratingSummary = summary;
        _reviewsLoading = false;
      });
    }
  }
  
  Future<void> _checkCanReview() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    
    if (user == null) return;
    
    final reviewService = Provider.of<ReviewService>(context, listen: false);
    final result = await reviewService.canUserReview(user.id, widget.product.id);
    
    if (mounted) {
      setState(() {
        _canReviewData = result;
      });
    }
  }

  Widget _buildReviewsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reviews Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _reviews.isEmpty ? 'Hãy là người đầu tiên đánh giá!' : 'Đánh giá sản phẩm',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_canReviewData != null && _canReviewData!['canReview'] == true)
                  TextButton.icon(
                    onPressed: () => _writeReview(),
                    icon: const Icon(Icons.edit, size: 16),
                    label: Text(_reviews.isEmpty ? 'Viết đánh giá đầu tiên' : 'Viết đánh giá'),
                  ),
              ],
            ),
            
            if (_reviewsLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_reviews.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_border,
                      size: 48,
                      color: Colors.blue[300],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Chưa có đánh giá nào',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chia sẻ trải nghiệm của bạn về sản phẩm này!',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  // Rating Summary
                  _buildRatingSummary(),
                  const SizedBox(height: 16),
                  
                  // Recent Reviews
                  ..._reviews.take(3).map((review) => _buildReviewItem(review)),
                  
                  if (_reviews.length > 3)
                    TextButton(
                      onPressed: () => _showAllReviews(),
                      child: Text('Xem tất cả ${_reviews.length} đánh giá'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRatingSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Average Rating
          Column(
            children: [
              Text(
                _ratingSummary.averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    size: 16,
                    color: index < _ratingSummary.averageRating
                        ? Colors.amber
                        : Colors.grey[300],
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                '${_ratingSummary.totalReviews} đánh giá',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          
          // Rating Breakdown
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final starCount = 5 - index;
                final count = _ratingSummary.ratingCounts[starCount] ?? 0;
                final percentage = _ratingSummary.totalReviews > 0
                    ? count / _ratingSummary.totalReviews
                    : 0.0;
                    
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('$starCount'),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 12, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$count',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildReviewItem(ProductReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).primaryColor,
                child: Text(
                  review.userName.isNotEmpty ? review.userName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (review.isVerifiedPurchase) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 16,
                            color: Colors.green[600],
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          return Icon(
                            Icons.star,
                            size: 14,
                            color: index < review.rating
                                ? Colors.amber
                                : Colors.grey[300],
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          Helpers.getTimeAgo(review.createdAt),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
  
  void _writeReview() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    
    if (user == null) {
      Helpers.showSnackBar(context, 'Vui lòng đăng nhập để đánh giá', isError: true);
      return;
    }
    
    if (_canReviewData == null || _canReviewData!['canReview'] != true) {
      final message = _canReviewData?['message'] ?? 'Không thể đánh giá sản phẩm này';
      Helpers.showSnackBar(context, message, isError: true);
      return;
    }
    
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => WriteReviewScreen(
          product: widget.product,
          orderId: _canReviewData!['orderId'],
          isVerifiedPurchase: _canReviewData!['verified'] ?? false,
        ),
      ),
    );
    
    if (result == true) {
      // Reload reviews after successful submission
      _loadReviews();
      _checkCanReview();
    }
  }
  
  void _showAllReviews() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Tất cả đánh giá (${_reviews.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _reviews.length,
                  itemBuilder: (context, index) {
                    return _buildReviewItem(_reviews[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addToCart() {
    if (_selectedColor == null) {
      Helpers.showSnackBar(context, 'Vui lòng chọn màu sắc', isError: true);
      return;
    }

    if (_selectedSize == null) {
      Helpers.showSnackBar(context, 'Vui lòng chọn kích thước', isError: true);
      return;
    }

    final cartItem = CartItem(
      productId: widget.product.id,
      productName: widget.product.name,
      productImage: widget.product.imageUrls.isNotEmpty ? widget.product.imageUrls.first : '',
      price: widget.product.price,
      quantity: _quantity,
      color: _selectedColor!,
      size: _selectedSize!,
    );

    Provider.of<CartProvider>(context, listen: false).addItem(cartItem);
    Helpers.showSnackBar(context, 'Đã thêm $_quantity sản phẩm vào giỏ hàng');
  }
}