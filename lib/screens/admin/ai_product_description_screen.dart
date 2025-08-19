import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/gemini_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_guard.dart';

class AIProductDescriptionScreen extends StatefulWidget {
  const AIProductDescriptionScreen({super.key});

  @override
  State<AIProductDescriptionScreen> createState() => _AIProductDescriptionScreenState();
}

class _AIProductDescriptionScreenState extends State<AIProductDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _brandController = TextEditingController();
  final _categoryController = TextEditingController();
  final _colorsController = TextEditingController();
  final _sizesController = TextEditingController();
  final _generatedDescriptionController = TextEditingController();

  bool _isGenerating = false;
  String? _generatedDescription;

  @override
  void dispose() {
    _productNameController.dispose();
    _brandController.dispose();
    _categoryController.dispose();
    _colorsController.dispose();
    _sizesController.dispose();
    _generatedDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Tạo Mô Tả Sản Phẩm'),
          elevation: 0,
          actions: [
            IconButton(
              onPressed: _resetForm,
              icon: const Icon(Icons.refresh),
              tooltip: 'Làm mới',
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card
                Card(
                  color: Colors.blue.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: Colors.blue[700],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Tạo Mô Tả Sản Phẩm',
                                style: TextStyle(
                                  color: Colors.blue[700],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sử dụng AI để tạo mô tả sản phẩm chuyên nghiệp và hấp dẫn',
                                style: TextStyle(
                                  color: Colors.blue[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Input Form
                _buildInputSection(),
                const SizedBox(height: 24),

                // Generate Button
                _buildGenerateButton(),
                const SizedBox(height: 24),

                // Generated Description Section
                if (_generatedDescription != null) _buildResultSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.input,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông tin sản phẩm',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Product Name
            TextFormField(
              controller: _productNameController,
              decoration: const InputDecoration(
                labelText: 'Tên sản phẩm *',
                hintText: 'VD: Nike Air Max 270',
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

            // Brand
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: 'Thương hiệu *',
                hintText: 'VD: Nike, Adidas, Converse',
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

            // Category
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Danh mục',
                hintText: 'VD: Giày thể thao, Sneaker, Boots',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Colors
            TextFormField(
              controller: _colorsController,
              decoration: const InputDecoration(
                labelText: 'Màu sắc có sẵn',
                hintText: 'VD: Trắng, Đen, Xanh (phân cách bằng dấu phẩy)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.palette_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Sizes
            TextFormField(
              controller: _sizesController,
              decoration: const InputDecoration(
                labelText: 'Size có sẵn',
                hintText: 'VD: 39, 40, 41, 42 (phân cách bằng dấu phẩy)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.straighten_outlined),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isGenerating ? null : _generateDescription,
        icon: _isGenerating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.auto_awesome),
        label: Text(_isGenerating ? 'Đang tạo mô tả...' : 'Tạo mô tả bằng AI'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mô tả được tạo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    IconButton(
                      onPressed: _copyDescription,
                      icon: const Icon(Icons.copy),
                      tooltip: 'Sao chép',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        foregroundColor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _regenerateDescription,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Tạo lại',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.green.withOpacity(0.1),
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Generated Description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: SelectableText(
                _generatedDescription!,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Statistics
            _buildStatistics(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    final words = _generatedDescription!.split(' ').length;
    final characters = _generatedDescription!.length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.analytics_outlined,
            color: Colors.blue[700],
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            'Thống kê: $words từ, $characters ký tự',
            style: TextStyle(
              color: Colors.blue[700],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateDescription() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final geminiService = GeminiService();
      
      // Parse colors and sizes
      final colors = _colorsController.text
          .split(',')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList();
      
      final sizesText = _sizesController.text.trim();
      final sizes = sizesText.isNotEmpty
          ? sizesText
              .split(',')
              .map((s) => double.tryParse(s.trim()))
              .where((s) => s != null)
              .cast<double>()
              .toList()
          : <double>[];

      final description = await geminiService.generateProductDescription(
        productName: _productNameController.text.trim(),
        category: _categoryController.text.trim().isNotEmpty 
            ? _categoryController.text.trim() 
            : 'giày',
        brand: _brandController.text.trim(),
        colors: colors.isNotEmpty ? colors : null,
        sizes: sizes.isNotEmpty ? sizes : null,
      );

      if (mounted) {
        setState(() {
          _generatedDescription = description ?? 'Không thể tạo mô tả. Vui lòng thử lại.';
          _generatedDescriptionController.text = _generatedDescription!;
        });

        if (description != null) {
          Helpers.showSnackBar(context, 'Đã tạo mô tả sản phẩm thành công!');
        } else {
          Helpers.showSnackBar(
            context, 
            'Không thể tạo mô tả. Vui lòng kiểm tra kết nối mạng.',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _generatedDescription = 'Có lỗi xảy ra: ${e.toString()}';
        });
        Helpers.showSnackBar(
          context, 
          'Có lỗi xảy ra khi tạo mô tả: ${e.toString()}', 
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _regenerateDescription() async {
    if (_generatedDescription != null) {
      await _generateDescription();
    }
  }

  void _copyDescription() {
    if (_generatedDescription != null) {
      Clipboard.setData(ClipboardData(text: _generatedDescription!));
      Helpers.showSnackBar(context, 'Đã sao chép mô tả vào clipboard');
    }
  }

  void _resetForm() {
    _productNameController.clear();
    _brandController.clear();
    _categoryController.clear();
    _colorsController.clear();
    _sizesController.clear();
    _generatedDescriptionController.clear();
    setState(() {
      _generatedDescription = null;
    });
  }
}