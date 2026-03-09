import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/ai_recognition/data/services/image_recognition.service.dart';

class BrandDetectionTestWidget extends StatefulWidget {
  @override
  _BrandDetectionTestWidgetState createState() =>
      _BrandDetectionTestWidgetState();
}

class _BrandDetectionTestWidgetState extends State<BrandDetectionTestWidget> {
  final ImageRecognitionService _service = ImageRecognitionService();
  String _result = '';

  void _testBrandDetection() {
    // Test với các sample text
    final testTexts = [
      'NIKE Just Do It',
      'adidas Three Stripes',
      'YONEX BADMINTON',
      'Victor Racket',
      'PUMA Cat Logo',
      'Under Armour UA',
      'Random text without brand',
    ];

    String result = '🧪 Brand Detection Test Results:\n\n';

    for (String text in testTexts) {
      result += 'Input: "$text"\n';
      final brands = _service.detectBrandsFromTextTest(text);
      result += 'Detected: ${brands.join(", ")}\n';
      result += '---\n';
    }

    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Brand Detection Test'),
        backgroundColor: Colors.deepOrange,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _testBrandDetection,
              child: Text('Test Brand Detection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(_result, style: TextStyle(fontFamily: 'monospace')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
