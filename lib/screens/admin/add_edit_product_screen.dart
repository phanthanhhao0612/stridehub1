import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../models/category.dart' as app_category;
import '../../core/utils/helpers.dart';
import '../../services/image_picker_service.dart';
import '../../services/image_upload_service.dart';
import '../../services/category_provider.dart';
import '../../services/product_provider.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();

  final List<String> _colors = [];
  final List<double> _sizes = [];
  final List<String> _imageUrls = [];

  final _colorController = TextEditingController();
  final _sizeController = TextEditingController();

  String? _selectedCategoryId;
  bool _isLoading = false;
  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false).loadCategories();
    });
    if (_isEditing) {
      _loadProductData();
    }
  }

  void _loadProductData() {
    final product = widget.product!;
    _nameController.text = product.name;
    _brandController.text = product.brand;
    _selectedCategoryId = product.categoryId;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toStringAsFixed(0);
    _stockController.text = product.stockQuantity.toString();
    _colors.addAll(product.colors);
    _sizes.addAll(product.sizes);
    _imageUrls.addAll(product.imageUrls);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _colorController.dispose();
    _sizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa sản phẩm' : 'Thêm sản phẩm mới'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information
              _buildSectionCard(
                title: 'Thông tin cơ bản',
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên sản phẩm *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.shopping_bag_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập tên sản phẩm';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _brandController,
                    decoration: const InputDecoration(
                      labelText: 'Thương hiệu *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập thương hiệu';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  Consumer<CategoryProvider>(
                    builder: (context, categoryProvider, child) {
                      return DropdownButtonFormField<String>(
                        value: _selectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Danh mục *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        hint: const Text('Chọn danh mục sản phẩm'),
                        items: categoryProvider.categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category.id,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategoryId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng chọn danh mục';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả sản phẩm *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.description_outlined),
                    ),
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập mô tả sản phẩm';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Price and Stock
              _buildSectionCard(
                title: 'Giá và số lượng',
                children: [
                  TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Giá (VNĐ) *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập giá sản phẩm';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Giá phải lớn hơn 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _stockController,
                    decoration: const InputDecoration(
                      labelText: 'Số lượng tồn kho *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.inventory_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số lượng';
                      }
                      final stock = int.tryParse(value);
                      if (stock == null || stock < 0) {
                        return 'Số lượng phải lớn hơn hoặc bằng 0';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Colors
              _buildSectionCard(
                title: 'Màu sắc',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _colorController,
                          decoration: const InputDecoration(
                            labelText: 'Thêm màu sắc',
                            border: OutlineInputBorder(),
                            hintText: 'VD: Trắng, Đen, Xanh',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addColor,
                        child: const Text('Thêm'),
                      ),
                    ],
                  ),
                  if (_colors.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _colors.map((color) => Chip(
                        label: Text(color),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => _removeColor(color),
                      )).toList(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Sizes
              _buildSectionCard(
                title: 'Kích thước',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _sizeController,
                          decoration: const InputDecoration(
                            labelText: 'Thêm size',
                            border: OutlineInputBorder(),
                            hintText: 'VD: 39, 40, 41',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addSize,
                        child: const Text('Thêm'),
                      ),
                    ],
                  ),
                  if (_sizes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sizes.map((size) => Chip(
                        label: Text(size.toString()),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => _removeSize(size),
                      )).toList(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Images
              _buildSectionCard(
                title: 'Hình ảnh',
                children: [
                  // Image upload buttons
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : () => _pickAndUploadImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Chụp ảnh'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Manual URL input (as fallback)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _imageUrlController,
                          decoration: const InputDecoration(
                            labelText: 'URL hình ảnh (tuỳ chọn)',
                            border: OutlineInputBorder(),
                            hintText: 'https://example.com/image.jpg',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addImageUrl,
                        child: const Text('Thêm'),
                      ),
                    ],
                  ),
                  if (_imageUrls.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imageUrls.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _imageUrls[index],
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removeImageUrl(index),
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Đang lưu...'),
                    ],
                  )
                      : Text(
                    _isEditing ? 'Cập nhật sản phẩm' : 'Thêm sản phẩm',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  void _addColor() {
    final color = _colorController.text.trim();
    if (color.isNotEmpty && !_colors.contains(color)) {
      setState(() {
        _colors.add(color);
        _colorController.clear();
      });
    }
  }

  void _removeColor(String color) {
    setState(() {
      _colors.remove(color);
    });
  }

  void _addSize() {
    final sizeText = _sizeController.text.trim();
    final size = double.tryParse(sizeText);
    if (size != null && !_sizes.contains(size)) {
      setState(() {
        _sizes.add(size);
        _sizeController.clear();
      });
    }
  }

  void _removeSize(double size) {
    setState(() {
      _sizes.remove(size);
    });
  }

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty && !_imageUrls.contains(url)) {
      setState(() {
        _imageUrls.add(url);
        _imageUrlController.clear();
      });
    }
  }

  void _removeImageUrl(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Show progress indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(strokeWidth: 2),
              SizedBox(width: 16),
              Text('Đang tải ảnh lên...'),
            ],
          ),
          duration: Duration(seconds: 10),
        ),
      );

      final result = await ImagePickerService.pickAndUploadImage(
        source: source,
        name: 'product_${DateTime.now().millisecondsSinceEpoch}',
        maxSizeInMB: 10.0, // Limit to 10MB for products
      );

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        if (result?.success == true && result?.imageUrl != null) {
          setState(() {
            _imageUrls.add(result!.imageUrl!);
          });

          Helpers.showSnackBar(context, 'Tải ảnh lên thành công!');
        } else {
          final errorMessage = result?.errorMessage ?? 'Không thể tải ảnh lên';
          Helpers.showSnackBar(context, errorMessage, isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Helpers.showSnackBar(
          context,
          'Có lỗi xảy ra khi tải ảnh: ${e.toString()}',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      Helpers.showSnackBar(context, 'Vui lòng chọn danh mục', isError: true);
      return;
    }

    if (_colors.isEmpty) {
      Helpers.showSnackBar(context, 'Vui lòng thêm ít nhất một màu sắc', isError: true);
      return;
    }

    if (_sizes.isEmpty) {
      Helpers.showSnackBar(context, 'Vui lòng thêm ít nhất một kích thước', isError: true);
      return;
    }

    if (_imageUrls.isEmpty) {
      Helpers.showSnackBar(context, 'Vui lòng thêm ít nhất một ảnh sản phẩm', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);

      final now = DateTime.now();
      final product = Product(
        id: _isEditing ? widget.product!.id : '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        categoryId: _selectedCategoryId!,
        brand: _brandController.text.trim(),
        colors: List<String>.from(_colors),
        sizes: List<double>.from(_sizes),
        imageUrls: List<String>.from(_imageUrls),
        stockQuantity: int.parse(_stockController.text),
        isActive: true,
        createdAt: _isEditing ? widget.product!.createdAt : now,
        updatedAt: now,
      );

      bool success;
      if (_isEditing) {
        success = await productProvider.updateProduct(product);
      } else {
        success = await productProvider.addProduct(product);
      }

      if (mounted) {
        if (success) {
          Helpers.showSnackBar(
              context,
              _isEditing ? 'Cập nhật sản phẩm thành công!' : 'Thêm sản phẩm thành công!'
          );
          Navigator.of(context).pop(true);
        } else {
          final errorMessage = productProvider.errorMessage ?? 'Có lỗi xảy ra. Vui lòng thử lại.';
          Helpers.showSnackBar(context, errorMessage, isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, 'Có lỗi xảy ra: ${e.toString()}', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}