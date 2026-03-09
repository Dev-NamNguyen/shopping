import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class CompanyInfoScreen extends StatelessWidget {
  const CompanyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return Container(
      color: Colors.black,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.only(bottom: 16.0),
              child: _logoVNB(),
            ),
            _buildSectionTitle('THÔNG TIN CHUNG'),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContactInfo(
                    "VNB Sports",
                    "là hệ thống cửa hàng cầu lông với hơn 50 chi nhánh trên toàn quốc, cung cấp sỉ và lẻ các mặt hàng dụng cụ cầu lông từ phong trào tới chuyên nghiệp",
                    labelColor: colors.themeColor,
                    valueColor: colors.textDarkColor,
                  ),
                  const SizedBox(height: 8),
                  _buildQuote(
                    'Với sứ mệnh: "VNB cam kết mang đến những sản phẩm, dịch vụ chất lượng tốt nhất phục vụ cho người chơi thể thao để nâng cao sức khỏe của chính mình."',
                  ),
                  const SizedBox(height: 8),
                  _buildQuote(
                    'Tầm nhìn: "Trở thành nhà phân phối và sản xuất thể thao lớn nhất Việt Nam"',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('THÔNG TIN LIÊN HỆ'),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContactInfo(
                    'Hệ thống của hàng: ',
                    '1 Super Center, 5 shop Premium và 72 cửa hàng trên toàn quốc',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Hotline: ',
                    '0977508430 | 0338000308',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Email: ',
                    'info@shopvnb.com',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Hợp tác kinh doanh: ',
                    '0947342259 (Ms. Thảo)',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Hotline bán sỉ: ',
                    '0911 105 211',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Nhượng quyền thương hiệu: ',
                    '0334 741141 (Mr. Hậu)',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                  const SizedBox(height: 10.0),
                  _buildContactInfo(
                    'Than phiền dịch vụ: ',
                    '0334.741.141 (Mr. Hậu)',
                    labelColor: colors.textDarkColor,
                    valueColor: colors.themeColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('CHÍNH SÁCH'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Column(
                children: [
                  _buildPolicyItem(
                    'Thông tin về vận chuyển và giao nhận',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách đổi trả,hoàn tiền',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách bảo hành',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách xử lý khiếu nại',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách vận chuyển',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Điều khoản sử dụng',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách Bảo Mật Thông Tin',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Chính sách nhượng quyền',
                    color: colors.textDarkColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('HƯỚNG DẪN'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Column(
                children: [
                  _buildPolicyItem(
                    'Danh sách số tài khoản chính thức của các shop trong hệ thống VNB Sports',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Hướng dẫn cách chọn vợt cầu lông cho người mới chơi',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Hướng dẫn thanh toán',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Kiểm tra bảo hành',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'Kiểm tra đơn hàng',
                    color: colors.textDarkColor,
                  ),
                  _buildPolicyItem(
                    'HƯỚNG DẪN MUA HÀNG',
                    color: colors.textDarkColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _logoVNB() {
    return Image.asset(
      'assets/icons/white_logo.png',
      width: 150,
      height: 150,
      fit: BoxFit.cover,
    );
  }

  Widget _buildSectionTitle(String title, {Color? color}) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: color ?? Colors.white,
      ),
    );
  }

  Widget _buildQuote(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontStyle: FontStyle.italic)),
    );
  }

  Widget _buildContactInfo(
    String label,
    String value, {
    Color? labelColor,
    Color? valueColor,
  }) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 16),
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              color: labelColor ?? Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: ' $value',
            style: TextStyle(color: valueColor ?? Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyItem(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(color: color ?? Colors.black)),
          Expanded(
            child: Text(text, style: TextStyle(color: color ?? Colors.black)),
          ),
        ],
      ),
    );
  }
}
