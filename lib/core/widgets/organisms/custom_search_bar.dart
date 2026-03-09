import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class CustomSearchBar extends StatelessWidget {
  final String? hintText;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onBarPressed;
  final String? searchText;
  final bool isEnabled;

  const CustomSearchBar({
    super.key,
    this.hintText = 'Search items',
    this.onSearchPressed,
    this.onBarPressed,
    this.searchText,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Search Bar Container
          Expanded(
            child: GestureDetector(
              onTap: isEnabled ? onBarPressed : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: Row(
                  children: [
                    // Search Text or Hint
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (searchText != null && searchText!.isNotEmpty)
                            Text(
                              searchText!,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          else
                            Text(
                              hintText ?? 'Search items',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),

                    // Search Icon (optional, can be hidden)
                    if (!isEnabled) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.search, color: Colors.grey.shade400, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Search Button
          GestureDetector(
            onTap: isEnabled ? onSearchPressed : null,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isEnabled ? colors.themeColor : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.search, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}

// Alternative version with more visual elements
class CustomSearchBarWithIcons extends StatelessWidget {
  final String? hintText;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onBarPressed;
  final VoidCallback? onFilterPressed;
  final VoidCallback? onMicPressed;
  final String? searchText;
  final bool showFilter;
  final bool showMic;
  final bool isEnabled;

  const CustomSearchBarWithIcons({
    super.key,
    this.hintText = 'Search items',
    this.onSearchPressed,
    this.onBarPressed,
    this.onFilterPressed,
    this.onMicPressed,
    this.searchText,
    this.showFilter = false,
    this.showMic = false,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Search Bar Container
          Expanded(
            child: GestureDetector(
              onTap: isEnabled ? onBarPressed : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Search Icon
                    Icon(Icons.search, color: Colors.grey.shade400, size: 20),

                    const SizedBox(width: 12),

                    // Search Text or Hint
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (searchText != null && searchText!.isNotEmpty)
                            Text(
                              searchText!,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          else
                            Text(
                              hintText ?? 'Search items',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),

                    // Mic Icon
                    if (showMic) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: isEnabled ? onMicPressed : null,
                        child: Icon(
                          Icons.mic,
                          color: isEnabled
                              ? Colors.grey.shade600
                              : Colors.grey.shade400,
                          size: 20,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Filter Button
          if (showFilter) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: isEnabled ? onFilterPressed : null,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: Icon(
                  Icons.filter_list,
                  color:
                      isEnabled ? Colors.grey.shade700 : Colors.grey.shade400,
                  size: 20,
                ),
              ),
            ),
          ],

          const SizedBox(width: 8),

          // Search Button
          GestureDetector(
            onTap: isEnabled ? onSearchPressed : null,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isEnabled ? colors.themeColor : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isEnabled
                    ? [
                        BoxShadow(
                          color: colors.themeColor.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: const Icon(Icons.search, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple version with just text display
class SimpleSearchDisplay extends StatelessWidget {
  final String? displayText;
  final String? hintText;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color? borderColor;

  const SimpleSearchDisplay({
    super.key,
    this.displayText,
    this.hintText = 'Tìm kiếm sản phẩm...',
    this.onPressed,
    this.isEnabled = true,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colors.backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor ?? Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey.shade400, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayText ?? hintText ?? 'Tìm kiếm sản phẩm...',
                style: TextStyle(
                  fontSize: 12,
                  color: displayText != null && displayText!.isNotEmpty
                      ? Colors.black87
                      : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Icon(
                Icons.camera_alt_outlined,
                color: colors.itemColor2,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
