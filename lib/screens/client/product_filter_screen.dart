import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/product_provider.dart';
import '../../services/category_provider.dart';
import '../../models/category.dart' as app_category;

class ProductFilterScreen extends StatefulWidget {
  const ProductFilterScreen({super.key});

  @override
  State<ProductFilterScreen> createState() => _ProductFilterScreenState();
}

class _ProductFilterScreenState extends State<ProductFilterScreen> {
  // Filter state variables
  RangeValues _priceRange = const RangeValues(0, 10000000);
  List<String> _selectedBrands = [];
  List<String> _selectedColors = [];
  List<double> _selectedSizes = [];
  String? _selectedCategoryId;
  String _sortBy = 'name'; // name, price_low, price_high, newest
  
  // Available filter options (loaded from Firebase)
  List<String> _availableBrands = [];
  List<String> _availableColors = [];
  List<double> _availableSizes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      // Load data and initialize filters
      _loadFilterData(productProvider, categoryProvider);
    });
  }

  void _loadFilterData(ProductProvider productProvider, CategoryProvider categoryProvider) async {
    // Load categories and products data
    await categoryProvider.loadCategories();
    await productProvider.loadProducts();
    
    // Extract unique values from products
    final products = productProvider.products;
    final brands = products.map((p) => p.brand).toSet().toList()..sort();
    final colors = products.expand((p) => p.colors).toSet().toList()..sort();
    final sizes = products.expand((p) => p.sizes).toSet().toList()..sort();
    
    setState(() {
      _availableBrands = brands;
      _availableColors = colors;
      _availableSizes = sizes;
      _selectedCategoryId = productProvider.selectedCategoryId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bộ lọc sản phẩm'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _clearAllFilters,
            child: const Text(
              'Xóa tất cả',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sort Options
                  _buildSortSection(),
                  const SizedBox(height: 24),

                  // Price Range
                  _buildPriceRangeSection(),
                  const SizedBox(height: 24),

                  // Category Filter
                  _buildCategorySection(),
                  const SizedBox(height: 24),

                  // Brand Filter
                  _buildBrandSection(),
                  const SizedBox(height: 24),

                  // Color Filter
                  _buildColorSection(),
                  const SizedBox(height: 24),

                  // Size Filter
                  _buildSizeSection(),
                  const SizedBox(height: 80), // Space for bottom buttons
                ],
              ),
            ),
          ),

          // Bottom Action Buttons
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildSortSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sort, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Sắp xếp theo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildSortChip('Tên A-Z', 'name'),
                _buildSortChip('Giá thấp đến cao', 'price_low'),
                _buildSortChip('Giá cao đến thấp', 'price_high'),
                _buildSortChip('Mới nhất', 'newest'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, String value) {
    final isSelected = _sortBy == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _sortBy = value;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildPriceRangeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.attach_money, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Khoảng giá',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 10000000,
              divisions: 100,
              labels: RangeLabels(
                '${(_priceRange.start / 1000).round()}K',
                '${(_priceRange.end / 1000).round()}K',
              ),
              onChanged: (RangeValues values) {
                setState(() {
                  _priceRange = values;
                });
              },
            ),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Từ: ${(_priceRange.start / 1000).round()}K VNĐ',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  'Đến: ${(_priceRange.end / 1000).round()}K VNĐ',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.category, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Danh mục',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildCategoryChip('Tất cả', null),
                    ...productProvider.categories.map(
                      (category) => _buildCategoryChip(category.name, category.id),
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

  Widget _buildCategoryChip(String label, String? categoryId) {
    final isSelected = _selectedCategoryId == categoryId;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCategoryId = selected ? categoryId : null;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildBrandSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Thương hiệu',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableBrands.map((brand) {
                final isSelected = _selectedBrands.contains(brand);
                return FilterChip(
                  label: Text(brand),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedBrands.add(brand);
                      } else {
                        _selectedBrands.remove(brand);
                      }
                    });
                  },
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).primaryColor,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Màu sắc',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableColors.map((color) {
                final isSelected = _selectedColors.contains(color);
                return FilterChip(
                  label: Text(color),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedColors.add(color);
                      } else {
                        _selectedColors.remove(color);
                      }
                    });
                  },
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).primaryColor,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSizeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.straighten, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Kích thước',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableSizes.map((size) {
                final isSelected = _selectedSizes.contains(size);
                return FilterChip(
                  label: Text(size.toString()),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedSizes.add(size);
                      } else {
                        _selectedSizes.remove(size);
                      }
                    });
                  },
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).primaryColor,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _clearAllFilters,
                child: const Text('Xóa bộ lọc'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Áp dụng'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 10000000);
      _selectedBrands.clear();
      _selectedColors.clear();
      _selectedSizes.clear();
      _selectedCategoryId = null;
      _sortBy = 'name';
    });
    
    // Also clear filters in provider
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    productProvider.clearFilters();
  }

  void _applyFilters() {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    
    // Create filter criteria
    final filterCriteria = ProductFilterCriteria(
      priceRange: _priceRange,
      brands: _selectedBrands,
      colors: _selectedColors,
      sizes: _selectedSizes,
      categoryId: _selectedCategoryId,
      sortBy: _sortBy,
    );

    // Apply filters to provider
    productProvider.applyAdvancedFilters(filterCriteria);
    
    // Return to previous screen
    Navigator.of(context).pop();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_getFilterSummary()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getFilterSummary() {
    final filters = <String>[];
    
    if (_selectedCategoryId != null) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      final category = productProvider.getCategoryById(_selectedCategoryId!);
      if (category != null) {
        filters.add('Danh mục: ${category.name}');
      }
    }
    
    if (_selectedBrands.isNotEmpty) {
      filters.add('Thương hiệu: ${_selectedBrands.length}');
    }
    
    if (_selectedColors.isNotEmpty) {
      filters.add('Màu sắc: ${_selectedColors.length}');
    }
    
    if (_selectedSizes.isNotEmpty) {
      filters.add('Size: ${_selectedSizes.length}');
    }
    
    if (_priceRange.start > 0 || _priceRange.end < 10000000) {
      filters.add('Giá: ${(_priceRange.start / 1000).round()}K - ${(_priceRange.end / 1000).round()}K');
    }

    if (filters.isEmpty) {
      return 'Đã xóa tất cả bộ lọc';
    }
    
    return 'Đã áp dụng bộ lọc: ${filters.join(', ')}';
  }
}

/// Product filter criteria class
class ProductFilterCriteria {
  final RangeValues priceRange;
  final List<String> brands;
  final List<String> colors;
  final List<double> sizes;
  final String? categoryId;
  final String sortBy;

  ProductFilterCriteria({
    required this.priceRange,
    required this.brands,
    required this.colors,
    required this.sizes,
    this.categoryId,
    required this.sortBy,
  });

  @override
  String toString() {
    return 'ProductFilterCriteria('
        'priceRange: $priceRange, '
        'brands: $brands, '
        'colors: $colors, '
        'sizes: $sizes, '
        'categoryId: $categoryId, '
        'sortBy: $sortBy'
        ')';
  }
}