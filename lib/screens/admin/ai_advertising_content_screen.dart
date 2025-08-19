import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/gemini_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_guard.dart';

class AIAdvertisingContentScreen extends StatefulWidget {
  const AIAdvertisingContentScreen({super.key});

  @override
  State<AIAdvertisingContentScreen> createState() => _AIAdvertisingContentScreenState();
}

class _AIAdvertisingContentScreenState extends State<AIAdvertisingContentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _brandController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _occasionController = TextEditingController();

  bool _isGenerating = false;
  String _contentType = 'social_media';
  String? _generatedContent;

  final List<Map<String, String>> _contentTypes = [
    {'value': 'social_media', 'label': 'Mạng xã hội', 'icon': 'share'},
    {'value': 'email', 'label': 'Email Marketing', 'icon': 'email'},
    {'value': 'banner', 'label': 'Banner quảng cáo', 'icon': 'campaign'},
  ];

  @override
  void dispose() {
    _productNameController.dispose();
    _brandController.dispose();
    _originalPriceController.dispose();
    _salePriceController.dispose();
    _occasionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Tạo Nội Dung Quảng Cáo'),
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
                  color: Colors.orange.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.campaign,
                          color: Colors.orange[700],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Tạo Nội Dung Quảng Cáo',
                                style: TextStyle(
                                  color: Colors.orange[700],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tạo nội dung quảng cáo hấp dẫn cho các kênh marketing khác nhau',
                                style: TextStyle(
                                  color: Colors.orange[600],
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

                // Content Type Selection
                _buildContentTypeSection(),
                const SizedBox(height: 24),

                // Input Form
                _buildInputSection(),
                const SizedBox(height: 24),

                // Generate Button
                _buildGenerateButton(),
                const SizedBox(height: 24),

                // Generated Content Section
                if (_generatedContent != null) _buildResultSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentTypeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.filter_list,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Loại nội dung',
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
              children: _contentTypes.map((type) {
                final isSelected = _contentType == type['value'];
                return FilterChip(
                  label: Text(type['label']!),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _contentType = type['value']!;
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
                labelText: 'Thương hiệu',
                hintText: 'VD: Nike',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Price Section
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _originalPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Giá gốc (VNĐ)',
                      hintText: '0',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _salePriceController,
                    decoration: const InputDecoration(
                      labelText: 'Giá khuyến mãi (VNĐ)',
                      hintText: '0',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.local_offer),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Discount Display
            if (_originalPriceController.text.isNotEmpty && 
                _salePriceController.text.isNotEmpty)
              _buildDiscountDisplay(),

            // Occasion
            TextFormField(
              controller: _occasionController,
              decoration: const InputDecoration(
                labelText: 'Dịp đặc biệt',
                hintText: 'VD: Black Friday, Tết, Khai trương',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.celebration_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountDisplay() {
    final originalPrice = double.tryParse(_originalPriceController.text) ?? 0;
    final salePrice = double.tryParse(_salePriceController.text) ?? 0;
    
    if (originalPrice > 0 && salePrice > 0 && originalPrice > salePrice) {
      final discountPercent = ((originalPrice - salePrice) / originalPrice * 100).round();
      final savings = originalPrice - salePrice;
      
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.trending_down,
              color: Colors.green[700],
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Giảm $discountPercent% • Tiết kiệm ${Helpers.formatPrice(savings)}',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isGenerating ? null : _generateContent,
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
        label: Text(_isGenerating ? 'Đang tạo nội dung...' : 'Tạo nội dung quảng cáo'),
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
                  Icons.article,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Nội dung được tạo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    IconButton(
                      onPressed: _copyContent,
                      icon: const Icon(Icons.copy),
                      tooltip: 'Sao chép',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        foregroundColor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _regenerateContent,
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

            // Content Type Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _contentTypes.firstWhere((type) => type['value'] == _contentType)['label']!,
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Generated Content
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: SelectableText(
                _generatedContent!,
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
    final words = _generatedContent!.split(' ').length;
    final characters = _generatedContent!.length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.analytics_outlined,
            color: Colors.orange[700],
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            'Thống kê: $words từ, $characters ký tự',
            style: TextStyle(
              color: Colors.orange[700],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateContent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final geminiService = GeminiService();
      
      final originalPrice = double.tryParse(_originalPriceController.text);
      final salePrice = double.tryParse(_salePriceController.text);

      final content = await geminiService.generateAdvertisingContent(
        productName: _productNameController.text.trim(),
        description: 'Sản phẩm chất lượng cao từ ${_brandController.text.trim().isNotEmpty ? _brandController.text.trim() : 'thương hiệu uy tín'}',
        price: salePrice ?? originalPrice ?? 0,
      );

      if (mounted) {
        setState(() {
          _generatedContent = content ?? 'Không thể tạo nội dung. Vui lòng thử lại.';
        });

        if (content != null) {
          Helpers.showSnackBar(context, 'Đã tạo nội dung quảng cáo thành công!');
        } else {
          Helpers.showSnackBar(
            context, 
            'Không thể tạo nội dung. Vui lòng kiểm tra kết nối mạng.',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _generatedContent = 'Có lỗi xảy ra: ${e.toString()}';
        });
        Helpers.showSnackBar(
          context, 
          'Có lỗi xảy ra khi tạo nội dung: ${e.toString()}', 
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

  Future<void> _regenerateContent() async {
    if (_generatedContent != null) {
      await _generateContent();
    }
  }

  void _copyContent() {
    if (_generatedContent != null) {
      Clipboard.setData(ClipboardData(text: _generatedContent!));
      Helpers.showSnackBar(context, 'Đã sao chép nội dung vào clipboard');
    }
  }

  void _resetForm() {
    _productNameController.clear();
    _brandController.clear();
    _originalPriceController.clear();
    _salePriceController.clear();
    _occasionController.clear();
    setState(() {
      _generatedContent = null;
      _contentType = 'social_media';
    });
  }
}