import 'package:flutter/material.dart';
import '../../core/utils/helpers.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trợ giúp & Hỗ trợ'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Actions
            _buildQuickActionsSection(context),
            const SizedBox(height: 24),
            
            // FAQ
            _buildFAQSection(context),
            const SizedBox(height: 24),
            
            // Contact Info
            _buildContactSection(context),
            const SizedBox(height: 24),
            
            // Policy Links
            _buildPolicySection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hỗ trợ nhanh',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    context,
                    icon: Icons.chat_bubble_outline,
                    title: 'Chat hỗ trợ',
                    subtitle: 'Trò chuyện trực tiếp',
                    onTap: () => _openLiveChat(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    context,
                    icon: Icons.call,
                    title: 'Gọi hotline',
                    subtitle: '1900 xxxx',
                    onTap: () => _callHotline(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    context,
                    icon: Icons.email_outlined,
                    title: 'Gửi email',
                    subtitle: 'support@stridehub.com',
                    onTap: () => _sendEmail(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    context,
                    icon: Icons.local_shipping_outlined,
                    title: 'Tra cứu đơn hàng',
                    subtitle: 'Kiểm tra tình trạng',
                    onTap: () => _trackOrder(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQSection(BuildContext context) {
    final faqs = [
      {
        'question': 'Làm thế nào để đặt hàng?',
        'answer': 'Bạn có thể duyệt sản phẩm, thêm vào giỏ hàng và tiến hành thanh toán. Chúng tôi sẽ xác nhận đơn hàng và giao hàng trong thời gian sớm nhất.',
      },
      {
        'question': 'Thời gian giao hàng là bao lâu?',
        'answer': 'Thời gian giao hàng thông thường là 2-5 ngày làm việc tùy theo khu vực. Chúng tôi sẽ thông báo cho bạn khi đơn hàng được giao thành công.',
      },
      {
        'question': 'Tôi có thể đổi trả sản phẩm không?',
        'answer': 'Có, bạn có thể đổi trả sản phẩm trong vòng 30 ngày kể từ ngày nhận hàng. Sản phẩm phải còn nguyên vẹn và có hóa đơn mua hàng.',
      },
      {
        'question': 'Các phương thức thanh toán được hỗ trợ?',
        'answer': 'Chúng tôi hỗ trợ thanh toán bằng tiền mặt khi nhận hàng (COD), thẻ tín dụng, chuyển khoản ngân hàng và ví điện tử.',
      },
      {
        'question': 'Làm thế nào để kiểm tra tình trạng đơn hàng?',
        'answer': 'Bạn có thể kiểm tra tình trạng đơn hàng trong mục "Đơn hàng của tôi" hoặc sử dụng mã đơn hàng để tra cứu.',
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Câu hỏi thường gặp',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ...faqs.asMap().entries.map((entry) {
              final index = entry.key;
              final faq = entry.value;
              return Column(
                children: [
                  ExpansionTile(
                    title: Text(
                      faq['question']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          faq['answer']!,
                          style: TextStyle(
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (index < faqs.length - 1) const Divider(height: 1),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Liên hệ với chúng tôi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildContactItem(
              icon: Icons.location_on_outlined,
              title: 'Địa chỉ',
              content: '123 Đường ABC, Quận 1, TP.HCM',
            ),
            const SizedBox(height: 12),
            
            _buildContactItem(
              icon: Icons.phone_outlined,
              title: 'Hotline',
              content: '1900 xxxx (8:00 - 22:00)',
            ),
            const SizedBox(height: 12),
            
            _buildContactItem(
              icon: Icons.email_outlined,
              title: 'Email',
              content: 'support@stridehub.com',
            ),
            const SizedBox(height: 12),
            
            _buildContactItem(
              icon: Icons.access_time_outlined,
              title: 'Giờ làm việc',
              content: 'Thứ 2 - Chủ Nhật: 8:00 - 22:00',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                content,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPolicySection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chính sách & Điều khoản',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildPolicyItem(
              context,
              title: 'Chính sách bảo mật',
              subtitle: 'Cách chúng tôi bảo vệ thông tin cá nhân của bạn',
              onTap: () => _openPrivacyPolicy(context),
            ),
            const SizedBox(height: 8),
            
            _buildPolicyItem(
              context,
              title: 'Điều khoản sử dụng',
              subtitle: 'Quy định về việc sử dụng ứng dụng',
              onTap: () => _openTermsOfService(context),
            ),
            const SizedBox(height: 8),
            
            _buildPolicyItem(
              context,
              title: 'Chính sách đổi trả',
              subtitle: 'Quy định về đổi trả sản phẩm',
              onTap: () => _openReturnPolicy(context),
            ),
            const SizedBox(height: 8),
            
            _buildPolicyItem(
              context,
              title: 'Chính sách giao hàng',
              subtitle: 'Thông tin về việc giao hàng và phí vận chuyển',
              onTap: () => _openShippingPolicy(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  // Action methods
  void _openLiveChat(BuildContext context) {
    Helpers.showSnackBar(context, 'Tính năng chat trực tiếp sẽ có trong phiên bản tiếp theo');
  }

  void _callHotline(BuildContext context) {
    Helpers.showSnackBar(context, 'Hotline: 1900 xxxx');
  }

  void _sendEmail(BuildContext context) {
    Helpers.showSnackBar(context, 'Mở ứng dụng email để gửi: support@stridehub.com');
  }

  void _trackOrder(BuildContext context) {
    Navigator.of(context).pop();
    // Navigate to orders screen - implementation depends on navigation structure
  }

  void _openPrivacyPolicy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PolicyDetailScreen(
          title: 'Chính sách bảo mật',
          type: PolicyType.privacy,
        ),
      ),
    );
  }

  void _openTermsOfService(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PolicyDetailScreen(
          title: 'Điều khoản sử dụng',
          type: PolicyType.terms,
        ),
      ),
    );
  }

  void _openReturnPolicy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PolicyDetailScreen(
          title: 'Chính sách đổi trả',
          type: PolicyType.returns,
        ),
      ),
    );
  }

  void _openShippingPolicy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PolicyDetailScreen(
          title: 'Chính sách giao hàng',
          type: PolicyType.shipping,
        ),
      ),
    );
  }
}

enum PolicyType { privacy, terms, returns, shipping }

class PolicyDetailScreen extends StatelessWidget {
  final String title;
  final PolicyType type;

  const PolicyDetailScreen({
    super.key,
    required this.title,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Text(
              _getPolicyContent(),
              style: const TextStyle(
                height: 1.6,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPolicyContent() {
    switch (type) {
      case PolicyType.privacy:
        return '''
Chính sách bảo mật này mô tả cách StrideHub thu thập, sử dụng và bảo vệ thông tin cá nhân của bạn.

1. Thu thập thông tin
- Thông tin cá nhân: tên, email, số điện thoại, địa chỉ
- Thông tin đơn hàng và lịch sử mua hàng
- Thông tin thiết bị và cách bạn sử dụng ứng dụng

2. Sử dụng thông tin
- Xử lý đơn hàng và giao hàng
- Cải thiện dịch vụ và trải nghiệm người dùng
- Gửi thông báo quan trọng về đơn hàng
- Hỗ trợ khách hàng

3. Bảo vệ thông tin
- Mã hóa dữ liệu nhạy cảm
- Giới hạn quyền truy cập thông tin
- Không chia sẻ thông tin với bên thứ ba không được phép

4. Quyền của bạn
- Yêu cầu truy cập, sửa đổi hoặc xóa thông tin cá nhân
- Từ chối nhận email marketing
- Liên hệ với chúng tôi về bất kỳ vấn đề nào liên quan đến bảo mật

Liên hệ: privacy@stridehub.com
''';

      case PolicyType.terms:
        return '''
Điều khoản sử dụng này quy định việc sử dụng ứng dụng StrideHub.

1. Chấp nhận điều khoản
Bằng việc sử dụng ứng dụng, bạn đồng ý với các điều khoản này.

2. Tài khoản người dùng
- Bạn chịu tr책nhiệm bảo mật thông tin tài khoản
- Thông tin đăng ký phải chính xác và đầy đủ
- Không được chia sẻ tài khoản với người khác

3. Sử dụng dịch vụ
- Sử dụng ứng dụng cho mục đích hợp pháp
- Không được spam hoặc lạm dụng hệ thống
- Tuân thủ các quy định về thanh toán và giao hàng

4. Sở hữu trí tuệ
- Nội dung ứng dụng thuộc quyền sở hữu của StrideHub
- Không được sao chép hoặc phân phối nội dung trái phép

5. Giới hạn trách nhiệm
- StrideHub không chịu trách nhiệm cho thiệt hại gián tiếp
- Bạn sử dụng dịch vụ với rủi ro của chính mình

Cập nhật lần cuối: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}
''';

      case PolicyType.returns:
        return '''
Chính sách đổi trả sản phẩm tại StrideHub.

1. Điều kiện đổi trả
- Sản phẩm còn nguyên vẹn, chưa sử dụng
- Có hóa đơn mua hàng hoặc email xác nhận
- Trong vòng 30 ngày kể từ ngày nhận hàng
- Sản phẩm không bị hỏng do lỗi người dùng

2. Quy trình đổi trả
- Liên hệ hotline hoặc email hỗ trợ
- Cung cấp thông tin đơn hàng và lý do đổi trả
- Đóng gói sản phẩm theo hướng dẫn
- Gửi sản phẩm về địa chỉ được chỉ định

3. Thời gian xử lý
- Kiểm tra sản phẩm: 1-2 ngày làm việc
- Hoàn tiền: 3-7 ngày làm việc (tùy phương thức thanh toán)
- Đổi sản phẩm: 3-5 ngày làm việc

4. Chi phí đổi trả
- Lỗi từ nhà sản xuất: StrideHub chịu phí vận chuyển
- Đổi ý: khách hàng chịu phí vận chuyển 2 chiều
- Đổi size: miễn phí vận chuyển (1 lần/đơn hàng)

5. Trường hợp không được đổi trả
- Sản phẩm đã qua sử dụng
- Sản phẩm bị hỏng do lỗi người dùng
- Quá thời hạn 30 ngày
- Sản phẩm thuộc danh mục không đổi trả

Hotline hỗ trợ: 1900 xxxx
Email: returns@stridehub.com
''';

      case PolicyType.shipping:
        return '''
Chính sách giao hàng của StrideHub.

1. Khu vực giao hàng
- Toàn quốc
- Ưu tiên các thành phố lớn
- Một số khu vực xa có thể tính phí phụ

2. Thời gian giao hàng
- Nội thành TP.HCM, Hà Nội: 1-2 ngày
- Các tỉnh thành khác: 2-5 ngày
- Khu vực xa: 5-7 ngày
- Thời gian có thể kéo dài trong dịp lễ, tết

3. Phí vận chuyển
- Đơn hàng trên 500.000đ: Miễn phí
- Đơn hàng dưới 500.000đ: 30.000đ
- Khu vực xa: phí phụ 20.000-50.000đ
- COD: thêm 15.000đ

4. Đóng gói
- Sản phẩm được đóng gói cẩn thận
- Hộp giày nguyên vẹn (nếu yêu cầu)
- Chống sốc và chống nước
- Tem bảo hành và hóa đơn đầy đủ

5. Giao hàng
- Nhân viên giao hàng chuyên nghiệp
- Cho phép kiểm tra sản phẩm trước khi nhận
- Thanh toán COD (nếu chọn)
- Hỗ trợ giao hàng theo giờ (phụ phí)

6. Theo dõi đơn hàng
- Mã vận đơn sẽ được gửi qua SMS/Email
- Cập nhật tình trạng realtime trong ứng dụng
- Thông báo trước 1-2 giờ khi giao hàng

Hotline hỗ trợ: 1900 xxxx
Email: shipping@stridehub.com
''';
    }
  }
}