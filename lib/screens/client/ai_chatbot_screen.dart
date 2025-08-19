import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../services/gemini_service.dart';
import '../../services/product_provider.dart';
import '../../core/utils/helpers.dart';

class AIChatbotScreen extends StatefulWidget {
  const AIChatbotScreen({super.key});

  @override
  State<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends State<AIChatbotScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  List<Map<String, dynamic>> _availableProducts = [];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      await productProvider.loadProducts();
      
      setState(() {
        _availableProducts = productProvider.products.map((product) => {
          'id': product.id,
          'name': product.name,
          'brand': product.brand,
          'price': product.price,
          'colors': product.colors.toList(), // Ensure it's a List
          'sizes': product.sizes.map((s) => s.toString()).toList(), // Convert to strings
          'description': product.description,
          'stockQuantity': product.stockQuantity,
        }).toList();
      });
      
      debugPrint('Loaded ${_availableProducts.length} products for AI chatbot');
    } catch (e) {
      debugPrint('Error loading products for AI chatbot: $e');
      if (mounted) {
        Helpers.showSnackBar(context, 'Lỗi khi tải danh sách sản phẩm: $e', isError: true);
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        text: 'Xin chào! Tôi là trợ lý AI của StrideHub. Tôi có thể giúp bạn:\n\n'
              '• 🔍 Tìm kiếm và tư vấn giày phù hợp từ danh sách sản phẩm hiện có\n'
              '• 💰 So sánh giá và chất lượng các sản phẩm tại cửa hàng\n'
              '• 📝 Đưa ra lời khuyên dựa trên sản phẩm thực tế\n\n'
              'Lưu ý: Tôi chỉ tư vấn về các sản phẩm giày có sẵn tại StrideHub.\n'
              'Bạn cần tư vấn gì hôm nay?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy, size: 24),
            SizedBox(width: 8),
            Text('Trợ lý AI'),
          ],
        ),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Cập nhật danh sách sản phẩm',
          ),
          IconButton(
            onPressed: _showClearDialog,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Xóa cuộc trò chuyện',
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Typing Indicator
          if (_isTyping) _buildTypingIndicator(),

          // Message Input
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: 
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            // AI Avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.smart_toy,
                size: 20,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          // Message Bubble
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser 
                    ? Theme.of(context).primaryColor
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomRight: message.isUser 
                      ? const Radius.circular(4)
                      : const Radius.circular(18),
                  bottomLeft: !message.isUser 
                      ? const Radius.circular(4)
                      : const Radius.circular(18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: message.isUser 
                          ? Colors.white.withOpacity(0.7)
                          : Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (message.isUser) ...[
            const SizedBox(width: 8),
            // User Avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                size: 20,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.smart_toy,
              size: 20,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Đang trả lời',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Quick Actions
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.add),
                tooltip: 'Câu hỏi nhanh',
                onSelected: (value) {
                  _messageController.text = value;
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'Cho tôi xem danh sách các sản phẩm giày hiện có',
                    child: Text('Xem sản phẩm'),
                  ),
                  const PopupMenuItem(
                    value: 'Tư vấn giày thể thao phù hợp cho chạy bộ từ sản phẩm hiện có',
                    child: Text('Giày chạy bộ'),
                  ),
                  const PopupMenuItem(
                    value: 'So sánh giá các sản phẩm giày tại cửa hàng',
                    child: Text('So sánh giá'),
                  ),
                  const PopupMenuItem(
                    value: 'Giày nào phù hợp với ngân sách dưới 2 triệu?',
                    child: Text('Theo ngân sách'),
                  ),
                  const PopupMenuItem(
                    value: 'Sản phẩm nào đang có sẵn màu trắng?',
                    child: Text('Theo màu sắc'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Message Input Field
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Nhập câu hỏi của bạn...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (value) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 12),

            // Send Button
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _isTyping ? null : _sendMessage,
                icon: const Icon(Icons.send),
                color: Colors.white,
                tooltip: 'Gửi tin nhắn',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isTyping) return;

    // Add user message
    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isTyping = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // Debug logging
      debugPrint('Sending message to AI: $message');
      debugPrint('Available products count: ${_availableProducts.length}');
      
      // Get AI response
      final geminiService = GeminiService();
      final previousMessages = _messages
          .where((m) => !m.isUser)
          .take(3) // Last 3 AI messages for context
          .map((m) => m.text)
          .toList();

      debugPrint('Previous messages count: ${previousMessages.length}');

      final response = await geminiService.chatWithAssistant(
        message,
        previousMessages,
        availableProducts: _availableProducts,
      );
      
      debugPrint('AI response received: ${response?.length ?? 0} characters');

      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            text: response ?? 'Xin lỗi, tôi không thể trả lời lúc này. Vui lòng thử lại sau.',
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      // Log error to console
      debugPrint('AI Chatbot Error: $e');
      
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            text: 'Có lỗi xảy ra khi xử lý câu hỏi của bạn:\n\n'
                  'Lỗi: ${e.toString()}\n\n'
                  'Vui lòng thử lại hoặc liên hệ nhân viên hỗ trợ để được giúp đỡ.',
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes} phút trước';
    } else if (diff.inDays < 1) {
      return '${diff.inHours} giờ trước';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện'),
        content: const Text('Bạn có chắc chắn muốn xóa tất cả tin nhắn?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _messages.clear();
                _addWelcomeMessage();
              });
              Helpers.showSnackBar(context, 'Đã xóa cuộc trò chuyện');
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}