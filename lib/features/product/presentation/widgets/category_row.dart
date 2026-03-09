import 'package:flutter/material.dart';

class CategoryRow extends StatefulWidget {
  final Future<bool> Function(String) onCategorySelected;
  final String selectedKey;

  const CategoryRow({
    super.key,
    required this.onCategorySelected,
    required this.selectedKey,
  });

  @override
  State<CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<CategoryRow>
    with TickerProviderStateMixin {
  int selectedIndex = 0;
  bool isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  final List<Map<String, dynamic>> categories = [
    {
      'icon': "assets/icons_category/all_category.png",
      'image': null,
      'label': 'Tất cả',
      'key': 'all',
      'color': Colors.blue.shade600
    },
    {
      'icon': "assets/icons_category/racket_category.png",
      'image': null, // Vợt sử dụng icon cũ
      'label': 'Vợt',
      'key': 'racket',
      'color': Colors.green.shade600
    },
    {
      'icon': "assets/icons_category/shoes_category.webp",
      'image': 'assets/pngs/shoes.png', // Giày sử dụng hình ảnh
      'label': 'Giày',
      'key': 'shoes',
      'color': Colors.purple.shade600
    },
    {
      'icon': "assets/icons_category/teeshirt_category.png",
      'image': 'assets/pngs/tee_shirt.png', // Quần áo sử dụng hình ảnh
      'label': 'Quần áo',
      'key': 'tee-shirt',
      'color': Colors.red.shade600
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Ensure animation values stay within bounds
    _animationController.addListener(() {
      if (!mounted) return;
      try {
        final value = _animationController.value;
        if (value < 0.0 || value > 1.0) {
          _animationController.stop();
          _animationController.reset();
        }
      } catch (e) {
        debugPrint('Animation controller error: $e');
      }
    });

    // Set initial selectedIndex based on selectedKey
    _updateSelectedIndex();
  }

  void _updateSelectedIndex() {
    final newIndex = categories
        .indexWhere((category) => category['key'] == widget.selectedKey);
    final targetIndex = newIndex == -1 ? 0 : newIndex;

    if (selectedIndex != targetIndex) {
      setState(() {
        selectedIndex = targetIndex;
      });
    }
  }

  @override
  void didUpdateWidget(CategoryRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedKey != widget.selectedKey) {
      _updateSelectedIndex();
    }
  }

  @override
  void dispose() {
    // Stop and dispose animation controller safely
    if (_animationController.isAnimating) {
      _animationController.stop();
    }
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildCategoryIcon(
      Map<String, dynamic> category, bool isSelected, Color categoryColor) {
    final String? imagePath = category['icon'] as String?;

    if (imagePath != null) {
      // Sử dụng hình ảnh từ assets
      return Image.asset(
        category['icon'] as String,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        // color: isSelected ? Colors.white : Colors.grey.shade700,
        // errorBuilder: (context, error, stackTrace) {
        //   // Fallback to icon if image fails to load
        //   return Icon(
        //     category['icon'] as IconData,
        //     size: 32,
        //     color: isSelected ? Colors.white : Colors.grey.shade700,
        //   );
        // },
      );
    } else {
      //Sử dụng icon Material Design
      return Icon(
        category['icon'] as IconData,
        size: 32,
        color: isSelected ? Colors.white : Colors.grey.shade700,
      );
    }
  }

  Future<void> _onCategoryTap(int index) async {
    if (isLoading || selectedIndex == index) return;

    setState(() {
      isLoading = true;
    });

    await _animationController.forward();
    await _animationController.reverse();

    try {
      final success = await widget.onCategorySelected(categories[index]['key']);
      if (success && mounted) {
        setState(() {
          selectedIndex = index;
        });
      }
    } catch (e) {
      debugPrint('Error selecting category: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: 120,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedIndex == index;
          final categoryColor = category['color'] as Color;

          return GestureDetector(
            onTapDown: (_) {
              if (mounted && !_animationController.isAnimating) {
                try {
                  _animationController.forward();
                } catch (e) {
                  debugPrint('Animation forward error: $e');
                }
              }
            },
            onTapUp: (_) {
              if (mounted) {
                try {
                  _animationController.reverse();
                } catch (e) {
                  debugPrint('Animation reverse error: $e');
                }
              }
            },
            onTapCancel: () {
              if (mounted) {
                try {
                  _animationController.reverse();
                } catch (e) {
                  debugPrint('Animation cancel error: $e');
                }
              }
            },
            onTap: isLoading
                ? null
                : () async {
                    if (selectedIndex == index) return;

                    setState(() {
                      isLoading = true;
                    });

                    try {
                      if (_animationController.isAnimating) {
                        await _animationController.reverse();
                      }
                      final success = await widget
                          .onCategorySelected(category['key'] as String);
                      if (success && mounted) {
                        setState(() {
                          selectedIndex = index;
                        });
                      }
                    } catch (e) {
                      debugPrint('Error selecting category: $e');
                    } finally {
                      if (mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
                    }
                  },
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                final animationValue = _scaleAnimation.value;
                final scaleValue = selectedIndex == index
                    ? animationValue.clamp(0.8, 1.0)
                    : 1.0;
                return Transform.scale(
                  scale: scaleValue,
                  child: child!,
                );
              },
              child: Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(color: Colors.orange, width: 2)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    isLoading && selectedIndex == index
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.orange,
                              ),
                            ),
                          )
                        : _buildCategoryIcon(
                            category, isSelected, categoryColor),
                    const SizedBox(height: 8),
                    Text(
                      category['label'] as String,
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
