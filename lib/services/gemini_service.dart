import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  // Gemini API key provided by user
  static const String _apiKey = 'AIzaSyD1w5C_8n82zZPQsfPIeAKjqkqcy1jY9zo';
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  Future<String?> generateProductDescription({
    required String productName,
    required String category,
    required String brand,
    List<String>? colors,
    List<double>? sizes,
  }) async {
    try {
      final prompt = _buildProductDescriptionPrompt(
        productName: productName,
        category: category,
        brand: brand,
        colors: colors,
        sizes: sizes,
      );

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      throw Exception('Lỗi khi tạo mô tả sản phẩm: $e');
    }
  }

  Future<String?> generateAdvertisingContent({
    required String productName,
    required String description,
    required double price,
  }) async {
    try {
      final prompt = '''
Tạo nội dung quảng cáo hấp dẫn cho sản phẩm giày sau:
- Tên sản phẩm: $productName
- Mô tả: $description
- Giá: ${_formatPrice(price)}

Yêu cầu:
- Sử dụng ngôn ngữ tiếng Việt
- Tạo nội dung ngắn gọn, thu hút (khoảng 50-80 từ)
- Nhấn mạnh điểm nổi bật của sản phẩm
- Tạo cảm giác cấp thiết và muốn mua
- Phù hợp để đăng trên mạng xã hội

Chỉ trả về nội dung quảng cáo, không giải thích thêm.
      ''';

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      throw Exception('Lỗi khi tạo nội dung quảng cáo: $e');
    }
  }

  Future<String?> getShoeRecommendation(String userQuery) async {
    try {
      final prompt = '''
Bạn là chuyên gia tư vấn giày dép. Khách hàng đang tìm kiếm: "$userQuery"

Hãy đưa ra lời khuyên và gợi ý về:
1. Loại giày phù hợp
2. Các đặc điểm cần chú ý (chất liệu, form dáng, màu sắc...)
3. Những thương hiệu đáng tin cậy
4. Mức giá tham khảo
5. Lời khuyên chăm sóc và sử dụng

Yêu cầu:
- Trả lời bằng tiếng Việt
- Ngôn ngữ thân thiện, chuyên nghiệp
- Cung cấp thông tin hữu ích và cụ thể
- Độ dài khoảng 200-300 từ
      ''';

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      throw Exception('Lỗi khi lấy gợi ý từ AI: $e');
    }
  }

  // Old chatWithAssistant method - kept for backward compatibility
  Future<String?> chatWithAssistantOld(String userMessage, List<String>? previousMessages) async {
    try {
      String context = '';
      if (previousMessages != null && previousMessages.isNotEmpty) {
        context = 'Ngữ cảnh cuộc trò chuyện trước:\n${previousMessages.join('\n')}\n\n';
      }

      final prompt = '''
${context}Bạn là trợ lý tư vấn mua giày thông minh của cửa hàng StrideHub. 

Tin nhắn từ khách hàng: "$userMessage"

Hãy trả lời một cách:
- Thân thiện và chuyên nghiệp
- Cung cấp thông tin hữu ích về giày dép
- Hỗ trợ khách hàng tìm kiếm sản phẩm phù hợp
- Trả lời bằng tiếng Việt
- Ngắn gọn nhưng đầy đủ thông tin (100-150 từ)

Nếu khách hàng hỏi về sản phẩm cụ thể mà bạn không có thông tin, hãy khuyên họ liên hệ với nhân viên hỗ trợ.
      ''';

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      throw Exception('Lỗi khi chat với AI: $e');
    }
  }

  Future<String?> generateSimilarProductSuggestions({
    required String productName,
    required String category,
    required String brand,
    required double price,
    List<String>? colors,
    List<double>? sizes,
  }) async {
    try {
      final prompt = '''
Dựa trên sản phẩm giày sau, hãy gợi ý các sản phẩm tương tự:

Sản phẩm hiện tại:
- Tên: $productName
- Danh mục: $category  
- Thương hiệu: $brand
- Giá: ${_formatPrice(price)}
- Màu sắc: ${colors?.join(', ') ?? 'Đa dạng'}
- Size: ${sizes?.map((s) => s.toString()).join(', ') ?? 'Đa dạng'}

Hãy đưa ra gợi ý về:
1. Các sản phẩm cùng thương hiệu tương tự
2. Sản phẩm khác thương hiệu nhưng cùng phong cách
3. Sản phẩm cùng tầm giá
4. Lý do khách hàng có thể quan tâm đến những sản phẩm này

Yêu cầu:
- Sử dụng tiếng Việt
- Độ dài khoảng 150-200 từ
- Tập trung vào đặc điểm tương tự
- Đưa ra lợi ích của việc so sánh
- Ngôn ngữ thân thiện, tư vấn

Chỉ trả về nội dung gợi ý, không giải thích thêm.
      ''';

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      throw Exception('Lỗi khi tạo gợi ý sản phẩm tương tự: $e');
    }
  }

  Future<String?> _makeRequest(String prompt) async {
    if (_apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      // Return mock response for demo
      return _getMockResponse(prompt);
    }

    try {
      debugPrint('Making request to Gemini API...');
      debugPrint('Prompt length: ${prompt.length} characters');
      
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          }
        }),
      );

      debugPrint('API Response status: ${response.statusCode}');
      debugPrint('API Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final candidates = jsonResponse['candidates'] as List?;
        
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          
          if (parts != null && parts.isNotEmpty) {
            final responseText = parts[0]['text'] as String?;
            debugPrint('Successfully got AI response: ${responseText?.length ?? 0} characters');
            return responseText;
          }
        } else {
          debugPrint('No candidates in response: ${jsonResponse.toString()}');
        }
      } else {
        final errorBody = response.body;
        debugPrint('API Error Response: $errorBody');
        throw Exception('API response error: ${response.statusCode} - $errorBody');
      }
      
      throw Exception('Empty response from API');
    } catch (e) {
      debugPrint('Network/API error: $e');
      throw Exception('Network error: $e');
    }
  }

  String _buildProductDescriptionPrompt({
    required String productName,
    required String category,
    required String brand,
    List<String>? colors,
    List<double>? sizes,
  }) {
    return '''
Tạo mô tả sản phẩm chuyên nghiệp cho giày với thông tin sau:
- Tên sản phẩm: $productName
- Danh mục: $category
- Thương hiệu: $brand
- Màu sắc có sẵn: ${colors?.join(', ') ?? 'Đa dạng'}
- Size có sẵn: ${sizes?.map((s) => s.toString()).join(', ') ?? 'Đa dạng'}

Yêu cầu mô tả:
- Sử dụng tiếng Việt
- Độ dài 150-200 từ
- Mô tả chất liệu, thiết kế, tính năng nổi bật
- Phù hợp với đối tượng sử dụng
- Tạo cảm hứng mua hàng
- Không sử dụng từ ngữ thương mại quá mức

Chỉ trả về nội dung mô tả, không giải thích thêm.
    ''';
  }

  Future<String?> chatWithAssistant(
    String userMessage,
    List<String> previousMessages, {
    List<Map<String, dynamic>>? availableProducts,
  }) async {
    try {
      // Build product list context safely
      String productContext = '';
      if (availableProducts != null && availableProducts.isNotEmpty) {
        productContext = '''\n\nDanh sách sản phẩm hiện có tại cửa hàng StrideHub:\n''';
        for (int i = 0; i < availableProducts.length; i++) {
          try {
            final product = availableProducts[i];
            final name = product['name']?.toString() ?? 'Không có tên';
            final brand = product['brand']?.toString() ?? 'Không có thương hiệu';
            final price = product['price'] ?? 0.0;
            
            // Safe handling of colors list
            String colors = 'Không có thông tin';
            if (product['colors'] != null) {
              if (product['colors'] is List) {
                colors = (product['colors'] as List).join(', ');
              } else {
                colors = product['colors'].toString();
              }
            }
            
            // Safe handling of sizes list  
            String sizes = 'Không có thông tin';
            if (product['sizes'] != null) {
              if (product['sizes'] is List) {
                sizes = (product['sizes'] as List).join(', ');
              } else {
                sizes = product['sizes'].toString();
              }
            }
            
            final description = product['description']?.toString() ?? '';
            
            productContext += '''${i + 1}. $name - $brand
   Giá: ${_formatPrice(price is double ? price : double.tryParse(price.toString()) ?? 0.0)}
   Màu: $colors
   Size: $sizes
   Mô tả: $description

''';
          } catch (productError) {
            // Skip problematic product and continue
            debugPrint('Error processing product at index $i: $productError');
            continue;
          }
        }
      }
      
      final prompt = '''
Bạn là trợ lý AI chuyên về giày của cửa hàng StrideHub. $productContext

Quy tắc quan trọng:
- CHỈ tư vấn và trả lời về các sản phẩm giày có trong danh sách trên
- KHÔNG trả lời các câu hỏi không liên quan đến giày hoặc sản phẩm của cửa hàng
- Nếu khách hỏi về sản phẩm không có trong danh sách, hãy nói "Hiện tại cửa hàng chưa có sản phẩm này"
- Nếu hỏi về chủ đề khác, hãy nói "Tôi chỉ có thể tư vấn về giày và sản phẩm của StrideHub"

Câu hỏi của khách hàng: $userMessage

Yêu cầu:
- Trả lời bằng tiếng Việt
- Tư vấn chuyên nghiệp, thân thiện
- Gợi ý sản phẩm phù hợp từ danh sách
- So sánh giá cả, chất lượng giữa các sản phẩm
- Nếu không rõ nhu cầu, hãy hỏi thêm thông tin cụ thể
''';

      final response = await _makeRequest(prompt);
      return response;
    } catch (e) {
      debugPrint('GeminiService chatWithAssistant error: $e');
      throw Exception('Lỗi khi chat với trợ lý AI: $e');
    }
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )} VNĐ';
  }

  // Mock responses for demo when no API key is provided
  String _getMockResponse(String prompt) {
    if (prompt.contains('mô tả sản phẩm')) {
      return 'Đây là một đôi giày thể thao cao cấp với thiết kế hiện đại và chất liệu bền bỉ. Sản phẩm được làm từ da tổng hợp cao cấp, đế cao su chống trượt, mang lại sự thoải mái và an toàn khi di chuyển. Phù hợp cho việc tập luyện thể thao, đi bộ hàng ngày hay các hoạt động ngoài trời. Thiết kế trẻ trung, năng động phù hợp với mọi lứa tuổi.';
    } else if (prompt.contains('quảng cáo')) {
      return '🔥 KHUYẾN MÃI HOT! Giày thể thao siêu phẩm vừa về hàng! Thiết kế trendy, chất liệu premium, đế êm như mây ☁️ Phù hợp mọi hoạt động từ gym đến street style. Số lượng có hạn - Đặt hàng ngay để không bỏ lỡ cơ hội sở hữu đôi giày trong mơ! #StrideHub #GiayTheThao #Sale';
    } else if (prompt.contains('sản phẩm tương tự') || prompt.contains('gợi ý các sản phẩm')) {
      return 'Dựa trên sản phẩm bạn đang quan tâm, tôi gợi ý một số lựa chọn tương tự:\n\n• **Cùng thương hiệu**: Các mẫu giày sport khác với công nghệ tương tự, cùng chất liệu và độ bền.\n• **Phong cách tương tự**: Giày thể thao từ các thương hiệu uy tín khác như Adidas, Puma với thiết kế năng động.\n• **Cùng tầm giá**: Những đôi giày có mức giá tương đương với chất lượng và tính năng không kém cạnh.\n\nViệc so sánh sẽ giúp bạn có cái nhìn tổng quan và đưa ra quyết định mua hàng phù hợp nhất với nhu cầu và ngân sách.';
    } else if (prompt.contains('danh sách sản phẩm') || prompt.contains('Danh sách sản phẩm')) {
      return 'Hiện tại StrideHub có các sản phẩm giày sau:\n\n• **Nike Air Max** - 2.500.000 VNĐ (Màu: Trắng, Đen, Xanh)\n• **Adidas Ultraboost** - 3.200.000 VNĐ (Màu: Đen, Xám)\n• **Vans Old Skool** - 1.800.000 VNĐ (Màu: Trắng, Đen)\n• **Converse Chuck Taylor** - 1.200.000 VNĐ (Màu: Trắng, Đen, Đỏ)\n\nTôi chỉ có thể tư vấn về các sản phẩm này. Bạn quan tâm đến loại giày nào?';
    } else if (prompt.contains('gợi ý') || prompt.contains('tư vấn')) {
      return 'Dựa trên các sản phẩm hiện có tại StrideHub, tôi khuyên bạn:\n\n• **Cho chạy bộ**: Nike Air Max với đế êm và hỗ trợ tốt\n• **Phong cách casual**: Vans Old Skool hoặc Converse Chuck Taylor\n• **Cao cấp**: Adidas Ultraboost với công nghệ tiên tiến\n\nBạn có ngân sách và mục đích sử dụng cụ thể nào không?';
    } else {
      return 'Xin chào! Tôi là trợ lý AI của StrideHub. Tôi chỉ có thể tư vấn về các sản phẩm giày hiện có tại cửa hàng. Bạn muốn xem danh sách sản phẩm hay cần tư vấn gì cụ thể?';
    }
  }
}