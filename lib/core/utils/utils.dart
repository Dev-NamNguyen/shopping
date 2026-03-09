String convertValueToVND(dynamic value) {
  if (value == null) return '0đ';

  double numericValue = 0.0;
  if (value is double) {
    numericValue = value;
  } else if (value is int) {
    numericValue = value.toDouble();
  } else if (value is String) {
    numericValue = double.tryParse(value) ?? 0.0;
  } else {
    numericValue = 0.0;
  }

  return '${numericValue.toInt().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';
}

String removeVietnameseDiacritics(String str) {
  const vietnamese =
      'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
  const without =
      'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyydaaaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyd';
  // for (int i = 0; i < vietnamese.length; i++) {
  //   str = str.replaceAll(vietnamese[i], without[i]);
  // }
  for (int i = 0; i < str.length; i++) {
    if (str[i] == ' ') continue; // Skip spaces
    if (!vietnamese.contains(str[i])) {
      continue; // Skip non-Vietnamese characters
    }

    final index = vietnamese.indexOf(str[i]);
    str = str.replaceAll(str[i], without[index]);
  }
  return str;
}

/// Lấy từ đầu tiên của groupProduct (ví dụ: 'vot' từ 'vot-cau-long')
String getFirstWordFromGroupProduct(String groupProduct) {
  if (groupProduct.isEmpty) return '';
  return groupProduct.split('-').first;
}

/// So sánh từ đầu groupProduct với tên sản phẩm (không dấu, viết thường)
bool isProductMatchGroup(String groupProduct, String productName) {
  final firstWord = getFirstWordFromGroupProduct(groupProduct).toLowerCase();
  final name = removeVietnameseDiacritics(productName).toLowerCase();
  return name.contains(firstWord);
}

/// Helper function to convert image URLs to high quality versions
String convertImageUrl(String url, {String targetSize = '600x600'}) {
  if (url.isEmpty) return url;

  return url
      .replaceAll('/img/50x50/', '/img/$targetSize/')
      .replaceAll('/img/100x100/', '/img/$targetSize/')
      .replaceAll('/img/200x200/', '/img/$targetSize/')
      .replaceAll('/img/300x300/', '/img/$targetSize/');
}
