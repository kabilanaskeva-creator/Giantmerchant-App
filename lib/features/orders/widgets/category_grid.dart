import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Shared icon/badge helper for product categories and subcategories.
IconData iconForProductCategory(String label) {
  final c = label.toLowerCase();
  if (c.contains('cookie') ||
      c.contains('biscuit') ||
      c.contains('cream') ||
      c.contains('choco')) {
    return Icons.cookie_outlined;
  }
  if (c.contains('rice') || c.contains('grain') || c.contains('staple')) {
    return Icons.rice_bowl_outlined;
  }
  if (c.contains('oil') ||
      c.contains('ghee') ||
      c.contains('butter') ||
      c.contains('liquid')) {
    return Icons.water_drop_outlined;
  }
  if (c.contains('beverage') ||
      c.contains('tea') ||
      c.contains('coffee') ||
      c.contains('juice') ||
      c.contains('drink')) {
    return Icons.local_cafe_outlined;
  }
  if (c.contains('spice') ||
      c.contains('masala') ||
      c.contains('powder') ||
      c.contains('herb')) {
    return Icons.spa_outlined;
  }
  if (c.contains('pack') || c.contains('box') || c.contains('bag')) {
    return Icons.inventory_2_outlined;
  }
  return Icons.category_outlined;
}

/// Header + toggleable Search icon/bar + compact 5-column `ShopByCategoryGrid`.
class SearchableCategorySection extends StatefulWidget {
  const SearchableCategorySection({
    super.key,
    required this.title,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryTap,
    this.titleStyle,
  });

  final String title;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String> onCategoryTap;
  final TextStyle? titleStyle;

  @override
  State<SearchableCategorySection> createState() =>
      _SearchableCategorySectionState();
}

class _SearchableCategorySectionState extends State<SearchableCategorySection> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (!_showSearch) {
        _query = '';
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.categories
        .where((cat) => q.isEmpty || cat.toLowerCase().contains(q))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: widget.titleStyle ??
                    const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorTextHeading,
                    ),
              ),
            ),
            InkWell(
              key: const Key('category_search_toggle_btn'),
              onTap: _toggleSearch,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _showSearch
                      ? AppColors.brandForestGreen
                      : AppColors.brandGoldSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _showSearch
                        ? AppColors.brandForestGreen
                        : AppColors.brandGoldBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _showSearch ? Icons.close_rounded : Icons.search_rounded,
                  size: 18,
                  color: _showSearch
                      ? AppColors.brandGoldLight
                      : AppColors.brandForestGreen,
                ),
              ),
            ),
          ],
        ),
        if (_showSearch) ...[
          const SizedBox(height: 10),
          TextField(
            key: const Key('category_search_input'),
            controller: _searchController,
            autofocus: true,
            onChanged: (val) => setState(() => _query = val),
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.colorText,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search category...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.brandGoldDeep,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: AppColors.colorTextTertiary,
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        ShopByCategoryGrid(
          categories: filtered,
          selectedCategory: widget.selectedCategory,
          onCategoryTap: widget.onCategoryTap,
        ),
      ],
    );
  }
}

/// Compact 5-column horizontally scrollable `Shop by category` strip of
/// rounded icon + label cards.
class ShopByCategoryGrid extends StatelessWidget {
  const ShopByCategoryGrid({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryTap,
    this.visibleColumns = 5,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String> onCategoryTap;
  final int visibleColumns;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No matching categories',
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.colorTextSecondary,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final cols = visibleColumns < 1 ? 5 : visibleColumns;
        final itemWidth =
            ((constraints.maxWidth - spacing * (cols - 1)) / cols)
                .clamp(48.0, 110.0);

        return SingleChildScrollView(
          key: const Key('category_horizontal_scroll'),
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int index = 0; index < categories.length; index++) ...[
                if (index > 0) const SizedBox(width: spacing),
                SizedBox(
                  width: itemWidth,
                  child: _buildCategoryCard(categories[index]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryCard(String category) {
    final isSelected = category == selectedCategory;

    return InkWell(
      key: Key('shop_category_$category'),
      onTap: () => onCategoryTap(category),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brandGoldSurface
                    : AppColors.brandForestSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandForestGreen
                      : AppColors.brandGoldBorder,
                  width: isSelected ? 1.8 : 1,
                ),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: Color(0x1A06452F),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandForestGreen
                          : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.brandGold
                            : AppColors.brandGoldBorder,
                      ),
                    ),
                    child: Icon(
                      iconForProductCategory(category),
                      size: 18,
                      color: isSelected
                          ? AppColors.brandGoldLight
                          : AppColors.brandForestGreen,
                    ),
                  ),
                  if (isSelected)
                    const Positioned(
                      top: 3,
                      right: 3,
                      child: CircleAvatar(
                        radius: 7,
                        backgroundColor: AppColors.brandForestGreen,
                        child: Icon(
                          Icons.check_rounded,
                          size: 9,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            category,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.15,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected
                  ? AppColors.brandForestGreen
                  : AppColors.colorTextHeading,
            ),
          ),
        ],
      ),
    );
  }
}
