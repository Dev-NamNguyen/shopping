import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/recognition_result.model.dart';

class ImageRecognitionService {
  late ImageLabeler _imageLabeler;
  late ObjectDetector _objectDetector;
  late TextRecognizer _textRecognizer;

  // Map sport equipment labels to categories
  static const Map<String, String> _labelToCategory = {
    // Racket related
    'racket': 'racket',
    'tennis racket': 'racket',
    'badminton racket': 'racket',
    'squash racket': 'racket',
    'paddle': 'racket',

    // Shoes related
    'shoe': 'shoes',
    'sneaker': 'shoes',
    'boot': 'shoes',
    'footwear': 'shoes',
    'running shoe': 'shoes',
    'sports shoe': 'shoes',

    // Apparel related
    'shirt': 'tee-shirt',
    't-shirt': 'tee-shirt',
    'jersey': 'tee-shirt',
    'shorts': 'tee-shirt',
    'pants': 'tee-shirt',
    'clothing': 'tee-shirt',
    'sportswear': 'tee-shirt',

    // Accessories
    'bag': 'all',
    'backpack': 'all',
    'water bottle': 'all',
    'cap': 'all',
    'hat': 'all',
    'glove': 'all',
  };

  // Map thương hiệu thể thao phổ biến
  static const Map<String, Map<String, dynamic>> _sportsBrands = {
    'nike': {
      'name': 'Nike',
      'keywords': ['nike', 'swoosh', 'just do it'],
      'logo_patterns': ['✓', 'swoosh'],
      'country': 'USA',
    },
    'adidas': {
      'name': 'Adidas',
      'keywords': ['adidas', 'three stripes', '3 stripes'],
      'logo_patterns': ['⚡', 'three stripes'],
      'country': 'Germany',
    },
    'puma': {
      'name': 'Puma',
      'keywords': ['puma', 'cat'],
      'logo_patterns': ['puma cat'],
      'country': 'Germany',
    },
    'under armour': {
      'name': 'Under Armour',
      'keywords': ['under armour', 'ua'],
      'logo_patterns': ['ua'],
      'country': 'USA',
    },
    'new balance': {
      'name': 'New Balance',
      'keywords': ['new balance', 'nb'],
      'logo_patterns': ['nb', 'n'],
      'country': 'USA',
    },
    'converse': {
      'name': 'Converse',
      'keywords': ['converse', 'chuck taylor', 'all star'],
      'logo_patterns': ['star'],
      'country': 'USA',
    },
    'vans': {
      'name': 'Vans',
      'keywords': ['vans', 'off the wall'],
      'logo_patterns': ['vans'],
      'country': 'USA',
    },
    'reebok': {
      'name': 'Reebok',
      'keywords': ['reebok', 'delta'],
      'logo_patterns': ['delta'],
      'country': 'UK',
    },
    'fila': {
      'name': 'Fila',
      'keywords': ['fila'],
      'logo_patterns': ['fila'],
      'country': 'Italy',
    },
    'asics': {
      'name': 'ASICS',
      'keywords': ['asics', 'tiger'],
      'logo_patterns': ['tiger stripes'],
      'country': 'Japan',
    },
    'mizuno': {
      'name': 'Mizuno',
      'keywords': ['mizuno', 'runbird'],
      'logo_patterns': ['runbird'],
      'country': 'Japan',
    },
    'yonex': {
      'name': 'Yonex',
      'keywords': ['yonex'],
      'logo_patterns': ['yonex'],
      'country': 'Japan',
    },
    'victor': {
      'name': 'Victor',
      'keywords': ['victor'],
      'logo_patterns': ['victor'],
      'country': 'Taiwan',
    },
  };

  ImageRecognitionService() {
    _initializeRecognizers();
  }

  void _initializeRecognizers() {
    // Initialize Image Labeler
    final ImageLabelerOptions options = ImageLabelerOptions(
      confidenceThreshold: 0.5,
    );
    _imageLabeler = ImageLabeler(options: options);

    // Initialize Object Detector
    final ObjectDetectorOptions objectOptions = ObjectDetectorOptions(
      mode: DetectionMode.single,
      classifyObjects: true,
      multipleObjects: false,
    );
    _objectDetector = ObjectDetector(options: objectOptions);

    // Initialize Text Recognizer for brand detection
    _textRecognizer = TextRecognizer();
  }

  Future<List<RecognitionResult>> recognizeImage(String imagePath) async {
    try {
      // Validate image path
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file không tồn tại: $imagePath');
      }

      final inputImage = InputImage.fromFilePath(imagePath);

      // Parallel processing: Get labels and text recognition
      final futures = await Future.wait([
        _imageLabeler.processImage(inputImage),
        _textRecognizer.processImage(inputImage),
      ]);

      final List<ImageLabel> labels = futures[0] as List<ImageLabel>;
      final RecognizedText recognizedText = futures[1] as RecognizedText;

      // Debug: Log recognized text
      print('📝 Text Recognition Result: "${recognizedText.text}"');
      print('📝 Text blocks: ${recognizedText.blocks.length}');
      for (var block in recognizedText.blocks) {
        print('  Block text: "${block.text}"');
      }

      // Detect brands from text
      final detectedBrands = _detectBrandsFromText(recognizedText.text);

      // Log recognition results
      print('🔍 AI Recognition: Tìm thấy ${labels.length} labels');
      for (var label in labels) {
        print(
            '  - ${label.label}: ${(label.confidence * 100).toStringAsFixed(1)}%');
      }

      print(
          '🏷️ Brand Detection Results: ${detectedBrands.length} brands found');
      if (detectedBrands.isNotEmpty) {
        print('🏷️ Detected brands: ${detectedBrands.join(", ")}');
      } else {
        print('🏷️ No brands detected from text: "${recognizedText.text}"');
      }

      // Convert to recognition results
      List<RecognitionResult> results = [];

      for (ImageLabel label in labels) {
        // Only include labels with reasonable confidence
        if (label.confidence >= 0.3) {
          final category = _getCategoryFromLabel(label.label.toLowerCase());
          var suggestedProducts = _getSuggestedProducts(category);

          // Enhance with brand-specific products if brand detected
          if (detectedBrands.isNotEmpty) {
            final brandName = detectedBrands.first;
            suggestedProducts = _getBrandSpecificProducts(brandName, category);

            results.add(RecognitionResult(
              label: label.label,
              confidence: label.confidence,
              category: category,
              suggestedProducts: suggestedProducts,
              detectedBrand: brandName,
              brandCountry: _getBrandCountry(brandName),
            ));
          } else {
            results.add(RecognitionResult(
              label: label.label,
              confidence: label.confidence,
              category: category,
              suggestedProducts: suggestedProducts,
            ));
          }
        }
      }

      // Add brand-only results if no product detected but brand found
      if (results.isEmpty && detectedBrands.isNotEmpty) {
        for (String brand in detectedBrands) {
          results.add(RecognitionResult(
            label: 'Thương hiệu $brand',
            confidence: 0.8, // High confidence for brand detection
            category: 'brand',
            suggestedProducts: _getBrandSpecificProducts(brand, 'all'),
            detectedBrand: brand,
            brandCountry: _getBrandCountry(brand),
          ));
        }
      }

      // Sort by confidence
      results.sort((a, b) => b.confidence.compareTo(a.confidence));

      print(
          '✅ AI Recognition: Trả về ${results.length} kết quả có confidence >= 30%');
      return results;
    } catch (e) {
      print('❌ AI Recognition Error: $e');
      throw Exception('Lỗi nhận dạng ảnh: $e');
    }
  }

  String? _getBrandCountry(String brandName) {
    for (String brandKey in _sportsBrands.keys) {
      final brandData = _sportsBrands[brandKey]!;
      if ((brandData['name'] as String).toLowerCase() ==
          brandName.toLowerCase()) {
        return brandData['country'] as String;
      }
    }
    return null;
  }

  List<String> _detectBrandsFromText(String text) {
    print('🔍 Brand Detection Input: "$text"');

    List<String> detectedBrands = [];
    String lowerText = text.toLowerCase();

    print('🔍 Lowercase text: "$lowerText"');

    // Check for each brand in the text
    for (String brandKey in _sportsBrands.keys) {
      final brandData = _sportsBrands[brandKey]!;
      final keywords = brandData['keywords'] as List<String>;

      print(
          '🔍 Checking brand: ${brandData['name']} with keywords: ${keywords.join(", ")}');

      // Check if any keyword matches
      for (String keyword in keywords) {
        print('  🔍 Testing keyword: "$keyword"');
        if (lowerText.contains(keyword.toLowerCase())) {
          print('  ✅ MATCH FOUND for keyword: "$keyword"');
          detectedBrands.add(brandData['name'] as String);
          break; // Avoid duplicate detection
        } else {
          print('  ❌ No match for keyword: "$keyword"');
        }
      }
    }

    print('🔍 Final detected brands: ${detectedBrands.join(", ")}');
    return detectedBrands.toSet().toList(); // Remove duplicates
  }

  List<String> _getBrandSpecificProducts(String brand, String category) {
    // Base products for category
    List<String> products = _getSuggestedProducts(category);

    // Brand-specific enhancement
    switch (brand.toLowerCase()) {
      case 'nike':
        return _getNikeProducts(category);
      case 'adidas':
        return _getAdidasProducts(category);
      case 'puma':
        return _getPumaProducts(category);
      case 'yonex':
        return _getYonexProducts(category);
      case 'victor':
        return _getVictorProducts(category);
      case 'mizuno':
        return _getMizunoProducts(category);
      default:
        // Add brand prefix to generic products
        return products.map((product) => '$brand $product').toList();
    }
  }

  List<String> _getNikeProducts(String category) {
    switch (category) {
      case 'shoes':
        return [
          'Nike Air Max 270',
          'Nike Air Force 1',
          'Nike React Infinity Run',
          'Nike Zoom Freak',
          'Nike Court Vision Low',
        ];
      case 'tee-shirt':
        return [
          'Nike Dri-FIT Training Shirt',
          'Nike Sportswear Essential T-Shirt',
          'Nike Pro Combat Compression',
          'Nike Basketball Jersey',
          'Nike Running Tank Top',
        ];
      case 'racket':
        return [
          'Nike Tennis Racket Pro',
          'Nike Badminton Racket Elite',
          'Nike Sports Equipment',
        ];
      default:
        return [
          'Nike Sản phẩm thể thao',
          'Nike Phụ kiện thể thao',
          'Nike Equipment',
        ];
    }
  }

  List<String> _getAdidasProducts(String category) {
    switch (category) {
      case 'shoes':
        return [
          'Adidas Ultraboost 22',
          'Adidas Stan Smith',
          'Adidas Predator Freak',
          'Adidas Gazelle',
          'Adidas NMD R1',
        ];
      case 'tee-shirt':
        return [
          'Adidas 3-Stripes T-Shirt',
          'Adidas Climalite Training Shirt',
          'Adidas Originals Trefoil Tee',
          'Adidas Football Jersey',
          'Adidas Response Running Shirt',
        ];
      case 'racket':
        return [
          'Adidas Tennis Racket Adipower',
          'Adidas Badminton Racket Pro',
          'Adidas Sports Equipment',
        ];
      default:
        return [
          'Adidas Sản phẩm thể thao',
          'Adidas 3-Stripes Collection',
          'Adidas Originals',
        ];
    }
  }

  List<String> _getPumaProducts(String category) {
    switch (category) {
      case 'shoes':
        return [
          'Puma Suede Classic',
          'Puma RS-X',
          'Puma Future Football Boots',
          'Puma Cali Sport',
          'Puma Cell Endura',
        ];
      case 'tee-shirt':
        return [
          'Puma Essential T-Shirt',
          'Puma Training Shirt DryCELL',
          'Puma Football Jersey',
          'Puma Running Tank',
          'Puma Classics Logo Tee',
        ];
      default:
        return [
          'Puma Sản phẩm thể thao',
          'Puma Performance Collection',
          'Puma Lifestyle',
        ];
    }
  }

  List<String> _getYonexProducts(String category) {
    switch (category) {
      case 'racket':
        return [
          'Yonex Arcsaber 11',
          'Yonex Voltric Z-Force II',
          'Yonex Duora 10',
          'Yonex Nanoray 900',
          'Yonex Muscle Power 700',
        ];
      case 'shoes':
        return [
          'Yonex Power Cushion 65Z',
          'Yonex Aerus 3',
          'Yonex Comfort Z',
          'Yonex Power Cushion Eclipsion Z',
        ];
      case 'tee-shirt':
        return [
          'Yonex Tournament Shirt',
          'Yonex Badminton Jersey',
          'Yonex Competition Wear',
          'Yonex Training Shirt',
        ];
      default:
        return [
          'Yonex Sản phẩm cầu lông',
          'Yonex Professional Equipment',
          'Yonex Tournament Gear',
        ];
    }
  }

  List<String> _getVictorProducts(String category) {
    switch (category) {
      case 'racket':
        return [
          'Victor Jetspeed S 12',
          'Victor Thruster K 9900',
          'Victor Bravesword 12',
          'Victor DriveX 9X',
          'Victor Auraspeed 90S',
        ];
      case 'shoes':
        return [
          'Victor P9200',
          'Victor A960',
          'Victor SH-A610',
          'Victor P9210',
        ];
      case 'tee-shirt':
        return [
          'Victor Tournament Jersey',
          'Victor Badminton Shirt',
          'Victor Competition Wear',
          'Victor Training Shirt',
        ];
      default:
        return [
          'Victor Sản phẩm cầu lông',
          'Victor Professional Equipment',
          'Victor Tournament Series',
        ];
    }
  }

  List<String> _getMizunoProducts(String category) {
    switch (category) {
      case 'shoes':
        return [
          'Mizuno Wave Prophecy',
          'Mizuno Wave Rider 25',
          'Mizuno Wave Inspire 17',
          'Mizuno Wave Fang SS2',
          'Mizuno Wave Lightning Z6',
        ];
      case 'tee-shirt':
        return [
          'Mizuno DryLite T-Shirt',
          'Mizuno Running Jersey',
          'Mizuno Training Shirt',
          'Mizuno Volleyball Jersey',
        ];
      case 'racket':
        return [
          'Mizuno Badminton Racket Pro',
          'Mizuno Tennis Racket Elite',
          'Mizuno Sports Equipment',
        ];
      default:
        return [
          'Mizuno Sản phẩm thể thao',
          'Mizuno Performance Gear',
          'Mizuno Professional Equipment',
        ];
    }
  }

  String _getCategoryFromLabel(String label) {
    // Check exact matches first
    if (_labelToCategory.containsKey(label)) {
      return _labelToCategory[label]!;
    }

    // Check for partial matches
    for (String key in _labelToCategory.keys) {
      if (label.contains(key) || key.contains(label)) {
        return _labelToCategory[key]!;
      }
    }

    return 'all';
  }

  List<String> _getSuggestedProducts(String category) {
    switch (category) {
      case 'racket':
        return [
          'Vợt cầu lông Yonex Arcsaber 11',
          'Vợt tennis Wilson Pro Staff',
          'Vợt cầu lông Victor Jetspeed S',
        ];
      case 'shoes':
        return [
          'Giày cầu lông Mizuno Wave Fang',
          'Giày tennis Adidas Barricade',
          'Giày chạy bộ Nike Air Zoom',
        ];
      case 'tee-shirt':
        return [
          'Áo thể thao Nike Dri-FIT',
          'Quần short Adidas 3-Stripes',
          'Áo jersey Manchester United',
        ];
      default:
        return [
          'Tất cả sản phẩm thể thao',
          'Sản phẩm được đề xuất',
        ];
    }
  }

  // Public method for testing brand detection
  List<String> detectBrandsFromTextTest(String text) {
    return _detectBrandsFromText(text);
  }

  Future<void> dispose() async {
    await _imageLabeler.close();
    await _objectDetector.close();
    await _textRecognizer.close();
  }
}
