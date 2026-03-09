import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/model/title.model.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/border_theme.button.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';
import 'package:vnb_ban_hang/features/product/data/models/filter.model.dart';

class FilterProductWidget extends StatefulWidget {
  final FilterResponseModel? filters;
  final Map<String, List<String>>? initialSelected;
  final void Function(Map<String, List<String>> selectedFilters)? onApply;
  const FilterProductWidget({
    super.key,
    this.filters,
    this.initialSelected,
    this.onApply,
  });

  @override
  State<FilterProductWidget> createState() => _FilterProductWidgetState();
}

class _FilterProductWidgetState extends State<FilterProductWidget> {
  late Map<String, List<String>> selectedFilters;

  @override
  void initState() {
    super.initState();
    selectedFilters = Map<String, List<String>>.from(
      widget.initialSelected ?? {},
    );
  }

  void _onFilterChanged(String group, List<String> values) {
    setState(() {
      selectedFilters[group] = values;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final Size size = MediaQuery.of(context).size;
    return Container(
      color: colors.themeColor.withOpacity(0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: Container(
              width: size.width,
              color: colors.backgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    widget.filters?.filters.isNotEmpty ?? [].isNotEmpty
                        ? _defaultFilterWidget()
                        : const EmptyFilterWidget(),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            width: size.width,
            decoration: BoxDecoration(
              color: colors.backgroundColor,
              border: Border(
                top: BorderSide(color: Colors.grey.withOpacity(0.5)),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: BorderThemeButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      title: "Thoát",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ThemeButton(
                      onPressed: () {
                        if (widget.onApply != null) {
                          widget.onApply!(selectedFilters);
                        }
                        Navigator.pop(context);
                      },
                      title: "Áp dụng",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultFilterWidget() {
    final colors = context.resources.colors;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: widget.filters!.filters.map((filterGroup) {
          final groupKey = filterGroup.group;
          print('Filter group: $groupKey');
          final selected = selectedFilters[groupKey] ?? [];
          if (filterGroup.group == 'Chọn mức giá') {
            return PriceFilterWidget(
              priceTags: filterGroup.options
                  .map((e) => TitleModel(title: e.text))
                  .toList(),
              selected: selected,
              onChanged: (values) => _onFilterChanged(groupKey, values),
            );
          }
          return ExpandableGridText(
            title: filterGroup.group,
            items: filterGroup.options.map((e) => e.text).toList(),
            crossAxisCount: 2,
            defaultShow: 4,
            childAspectRatio: 4,
            divider: Divider(color: colors.itemColor.withOpacity(0.2)),
            initialSelected: selected,
            onChanged: (values) => _onFilterChanged(groupKey, values),
            itemBuilder: (context, index, expanded, isSelected, func) =>
                CheckboxTitle(
              title: filterGroup.options[index].text,
              value: isSelected,
              onChanged: (value) {
                func(value);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeader() {
    return Builder(
      builder: (context) {
        final Size size = MediaQuery.of(context).size;
        return SizedBox(
          height: 90,
          width: size.width,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bộ lọc tìm kiếm',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class EmptyFilterWidget extends StatelessWidget {
  const EmptyFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Text(
          'Không có bộ lọc nào được áp dụng.',
          style: TextStyle(fontSize: 14, color: colors.itemColor),
        ),
      ),
    );
  }
}

class CheckboxTitle extends StatelessWidget {
  final String title;
  final bool value;
  final Function(bool)? onChanged;
  const CheckboxTitle({
    super.key,
    required this.title,
    this.value = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final ValueNotifier<bool> _checkValue = ValueNotifier(value);

    void setCheckValue(bool value) {
      _checkValue.value = value;
      onChanged!(value);
    }

    return ValueListenableBuilder(
      valueListenable: _checkValue,
      builder: (context, isCheck, child) {
        return GestureDetector(
          onTap: () {
            setCheckValue(!isCheck);
          },
          child: !isCheck
              ? Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                  child: Center(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: colors.backgroundColor,
                    borderRadius: BorderRadius.circular(5.0),
                    border: Border.all(color: colors.themeColor, width: 1.0),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 2,
                        top: 2,
                        child: Icon(
                          Icons.check,
                          color: colors.themeColor,
                          size: 12,
                        ),
                      ),
                      Center(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            color: colors.themeColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class ExpandableGridText extends StatefulWidget {
  final List<String> items;
  final int crossAxisCount;
  final int defaultShow;
  final double childAspectRatio;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final String? title;
  final Widget? divider;
  final bool group; // Nếu true, chỉ chọn 1 tag
  final List<String>? initialSelected;
  final void Function(List<String>)? onChanged;
  final Widget Function(BuildContext, int, bool, bool, void Function(bool))
      itemBuilder;

  const ExpandableGridText({
    super.key,
    required this.items,
    this.crossAxisCount = 2,
    this.defaultShow = 4,
    this.childAspectRatio = 4,
    this.mainAxisSpacing = 8.0,
    this.crossAxisSpacing = 8.0,
    this.title,
    this.divider,
    this.group = false,
    this.initialSelected,
    this.onChanged,
    required this.itemBuilder,
  });

  @override
  State<ExpandableGridText> createState() => _ExpandableGridTextState();
}

class _ExpandableGridTextState extends State<ExpandableGridText> {
  late ValueNotifier<bool> showAll;
  late List<bool> selected;

  @override
  void initState() {
    super.initState();
    showAll = ValueNotifier(false);
    selected = List.generate(
      widget.items.length,
      (i) => widget.initialSelected?.contains(widget.items[i]) ?? false,
    );
  }

  @override
  void didUpdateWidget(covariant ExpandableGridText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != selected.length) {
      selected = List.generate(
        widget.items.length,
        (i) => widget.initialSelected?.contains(widget.items[i]) ?? false,
      );
    }
  }

  void _onItemChanged(int index, bool value) {
    setState(() {
      if (widget.group) {
        if (selected[index]) {
          selected[index] = false;
        } else {
          for (int i = 0; i < selected.length; i++) {
            selected[i] = false;
          }
          selected[index] = true;
        }
      } else {
        selected[index] = value;
      }
      if (widget.onChanged != null) {
        final values = <String>[];
        for (int i = 0; i < selected.length; i++) {
          if (selected[i]) values.add(widget.items[i]);
        }
        widget.onChanged!(values);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return ValueListenableBuilder<bool>(
      valueListenable: showAll,
      builder: (context, expanded, _) {
        final int itemCount = expanded
            ? widget.items.length
            : (widget.items.length > widget.defaultShow
                ? widget.defaultShow
                : widget.items.length);

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  widget.title!,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            GridView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itemCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.crossAxisCount,
                mainAxisSpacing: widget.mainAxisSpacing,
                crossAxisSpacing: widget.crossAxisSpacing,
                childAspectRatio: widget.childAspectRatio,
              ),
              itemBuilder: (context, index) => widget.itemBuilder(
                context,
                index,
                expanded,
                selected[index],
                (v) => _onItemChanged(index, v),
              ),
            ),
            // const SizedBox(height: 8),
            if (widget.items.length > widget.defaultShow)
              GestureDetector(
                onTap: () => showAll.value = !expanded,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      expanded ? 'Thu gọn' : 'Xem thêm',
                      style: TextStyle(fontSize: 12, color: colors.itemColor),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                    ),
                  ],
                ),
              ),
            if (widget.divider != null)
              Padding(
                padding: const EdgeInsets.only(top: 1.0),
                child: widget.divider,
              ),
          ],
        );
      },
    );
  }
}

class PriceFilterWidget extends StatelessWidget {
  final List<TitleModel> priceTags;
  final List<String>? selected;
  final void Function(List<String>)? onChanged;
  const PriceFilterWidget({
    super.key,
    this.priceTags = const [],
    this.selected,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final TextEditingController _fromPriceController = TextEditingController();
    final TextEditingController _toPriceController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: Text(
            'Khoảng giá (đ)',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: TextField(
                    controller: _fromPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'TỐI THIỂU',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    onSubmitted: (value) {
                      // if (value.isNotEmpty) {
                      //   _performNewSearch(value);
                      // }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: TextField(
                    controller: _toPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'TỐI ĐA',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    onChanged: (value) {},
                    onSubmitted: (value) {
                      // if (value.isNotEmpty) {
                      //   _performNewSearch(value);
                      // }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        if (priceTags.isNotEmpty)
          ExpandableGridText(
            items: priceTags.map((e) => e.title ?? "").toList(),
            crossAxisCount: 3,
            defaultShow: 6,
            childAspectRatio: 5,
            group: true,
            divider: Divider(color: colors.itemColor.withOpacity(0.2)),
            initialSelected: selected,
            onChanged: onChanged,
            itemBuilder: (context, index, expanded, isSelected, func) =>
                CheckboxTitle(
              title: priceTags[index].title ?? "",
              value: isSelected,
              onChanged: (value) {
                func(value);
              },
            ),
          ),
      ],
    );
  }
}
