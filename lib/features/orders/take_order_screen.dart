import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../models/customer_model.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_badge.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/push_notification_banner.dart';
import 'my_orders_screen.dart';
import 'order_details_screen.dart';
import 'widgets/catalog_product_card.dart';
import 'widgets/category_grid.dart';
import 'widgets/order_cart_sheet.dart';

enum _ProductQuickFilter { all, inStock, added }

/// Split-pane product catalog screen opened when tapping `Take Order`:
/// - Left vertical category rail (`All` + product categories with active Forest Green indicator)
/// - Right product list displaying full [CatalogProductCard] controls (Tier tag,
///   quantity stepper, editable Rate, and lowest-price alert validation)
/// - Bottom sticky order summary bar with `Mark Order`
class TakeOrderScreen extends StatefulWidget {
  const TakeOrderScreen({
    super.key,
    required this.customer,
    this.initialCategory,
    this.initialQuantities,
    this.initialCustomRates,
  });

  final CustomerModel customer;
  final String? initialCategory;
  final Map<String, int>? initialQuantities;
  final Map<String, double>? initialCustomRates;

  @override
  State<TakeOrderScreen> createState() => _TakeOrderScreenState();
}

class _TakeOrderScreenState extends State<TakeOrderScreen> {
  final Map<String, int> _quantities = {};
  final Map<String, double> _customRates = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedSubCategory; // null = All subcategories
  _ProductQuickFilter _quickFilter = _ProductQuickFilter.all;
  bool _isCategoryRailOpen = true;
  bool _isCategoryPickerOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    if (widget.initialQuantities != null) {
      _quantities.addAll(widget.initialQuantities!);
    }
    if (widget.initialCustomRates != null) {
      _customRates.addAll(widget.initialCustomRates!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _effectiveRateFor(ProductModel product) {
    return _customRates[product.id] ?? product.sellingPrice;
  }

  List<OrderItemModel> _buildOrderItems(List<ProductModel> catalog) {
    final items = <OrderItemModel>[];
    for (final product in catalog) {
      final qty = _quantities[product.id] ?? 0;
      if (qty > 0) {
        items.add(
          OrderItemModel(
            product: product,
            quantity: qty,
            unitRate: _effectiveRateFor(product),
          ),
        );
      }
    }
    return items;
  }

  bool _hasPriceLimitViolation(SalesDataService service, CustomerTier tier) {
    for (final product in service.products) {
      final qty = _quantities[product.id] ?? 0;
      final hasCustomRate = _customRates.containsKey(product.id);
      if (qty > 0 || hasCustomRate) {
        final rate = _effectiveRateFor(product);
        final lowest = service.lowestPriceLimitForProduct(product, tier);
        if (rate < lowest) {
          return true;
        }
      }
    }
    return false;
  }

  void _setProductQuantity(String productId, int newQty) {
    setState(() {
      if (newQty <= 0) {
        _quantities.remove(productId);
      } else {
        _quantities[productId] = newQty;
      }
    });
  }

  Future<void> _openCartSheet(SalesDataService service) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.colorBgContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final items = _buildOrderItems(service.products);
            final blocked = _hasPriceLimitViolation(
              service,
              widget.customer.tier,
            );
            return OrderCartSheet(
              customer: widget.customer,
              items: items,
              isBlockedByPriceLimit: blocked,
              onQuantityChanged: (productId, newQty) {
                _setProductQuantity(productId, newQty);
                setSheetState(() {});
              },
              onTakeOrder: () {
                Navigator.of(sheetContext).pop();
                _markOrderForReview(service);
              },
            );
          },
        );
      },
    );
  }

  void _markOrderForReview(SalesDataService service) {
    if (_hasPriceLimitViolation(service, widget.customer.tier)) {
      AppFeedback.showMessage(
        context,
        'Cannot mark order: one or more prices are below the Tier limit.',
        isError: true,
      );
      return;
    }

    final items = _buildOrderItems(service.products);
    if (items.isEmpty) {
      AppFeedback.showMessage(
        context,
        'Add at least one product quantity before marking the order.',
        isError: true,
      );
      return;
    }

    service.stageCurrentOrder(
      customer: widget.customer,
      items: items,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MyOrdersScreen()),
    );
  }

  void _saveAsDraft(SalesDataService service) {
    if (!widget.customer.hasTier) return;
    final items = _buildOrderItems(service.products);
    if (items.isEmpty) {
      AppFeedback.showMessage(
        context,
        'Add at least one product quantity before saving a draft.',
        isError: true,
      );
      return;
    }

    final order = service.createOrder(
      customer: widget.customer,
      items: items,
      status: OrderStatus.draft,
    );

    if (service.settings.enableOrderAlerts) {
      PushNotificationBanner.show(
        context,
        title: 'Draft Saved',
        message:
            '${order.orderNumber} · ${widget.customer.shopName} · ${AppFormatters.formatCurrency(order.totalAmount)}',
        onTap: () {
          final nav = GiantMerchantsApp.navigatorKey.currentState;
          nav?.push(
            MaterialPageRoute<void>(
              builder: (_) => OrderDetailsScreen(
                orderId: order.id,
                openCustomerOnBack: true,
              ),
            ),
          );
        },
      );
    } else {
      AppFeedback.showMessage(
        context,
        'Order ${order.orderNumber} saved as draft.',
        isSuccess: true,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final customer = widget.customer;
    final allProducts = service.products;

    final categories = <String>[];
    for (final p in allProducts) {
      if (!categories.contains(p.category)) {
        categories.add(p.category);
      }
    }

    final activeCategory =
        (_selectedCategory != null && categories.contains(_selectedCategory))
            ? _selectedCategory
            : (categories.isNotEmpty ? categories.first : null);

    final categoryProducts = allProducts
        .where((p) => activeCategory == null || p.category == activeCategory)
        .toList();

    final subCategories = <String>[];
    for (final p in categoryProducts) {
      if (p.subCategory.trim().isNotEmpty &&
          !subCategories.contains(p.subCategory)) {
        subCategories.add(p.subCategory);
      }
    }

    final selectedItems = _buildOrderItems(allProducts);
    final isBlockedByPriceLimit =
        _hasPriceLimitViolation(service, customer.tier);
    final totalUnits = selectedItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final totalGst = selectedItems.fold<double>(
      0.0,
      (sum, item) => sum + item.gstAmount,
    );
    final grandTotal = selectedItems.fold<double>(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );

    final bufferDetail = service.checkOrderBufferDetail(customer, grandTotal);

    final visibleProducts = categoryProducts.where((p) {
      if (_selectedSubCategory != null &&
          p.subCategory != _selectedSubCategory) {
        return false;
      }
      switch (_quickFilter) {
        case _ProductQuickFilter.all:
          break;
        case _ProductQuickFilter.inStock:
          if (p.stockQuantity <= 0) return false;
        case _ProductQuickFilter.added:
          if ((_quantities[p.id] ?? 0) <= 0) return false;
      }
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.subCategory.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        showLogo: false,
        titleWidget: InkWell(
          key: const Key('change_category_btn'),
          onTap: () => setState(
            () => _isCategoryPickerOpen = !_isCategoryPickerOpen,
          ),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  activeCategory ?? 'Categories',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Flexible(
                      child: Text(
                        'Change category',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.brandGoldLight,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      _isCategoryPickerOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.brandGoldLight,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (totalUnits > 0)
            TextButton(
              onPressed: () => _saveAsDraft(service),
              child: const Text(
                'Save Draft',
                style: TextStyle(
                  color: AppColors.brandGoldLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: IconButton(
                key: const Key('take_order_cart_btn'),
                tooltip: 'Order Cart',
                onPressed: () => _openCartSheet(service),
                icon: AntBadge(
                  count: selectedItems.length,
                  badgeColor: AppColors.brandGold,
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 21,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (bufferDetail.isExceeded)
                Container(
                  key: const Key('take_order_limit_exceeded_banner'),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.colorErrorBg,
                    border: Border(
                      bottom: BorderSide(color: AppColors.colorErrorBorder),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.cancel_rounded,
                        color: AppColors.colorError,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Order limit exceeded: ${bufferDetail.summaryWithHint}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.colorError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Split-pane body: Left vertical subcategories + Right product list
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Collapsible Left Subcategory Rail
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: _isCategoryRailOpen ? 78 : 34,
                      decoration: const BoxDecoration(
                        color: AppColors.colorBgContainer,
                        border: Border(
                          right: BorderSide(color: AppColors.brandGoldBorder),
                        ),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            key: const Key('category_rail_toggle_btn'),
                            onTap: () => setState(
                              () => _isCategoryRailOpen = !_isCategoryRailOpen,
                            ),
                            child: Container(
                              height: 34,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.brandGoldSurface,
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColors.brandGoldBorder,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: _isCategoryRailOpen
                                    ? MainAxisAlignment.spaceBetween
                                    : MainAxisAlignment.center,
                                children: [
                                  if (_isCategoryRailOpen)
                                    const Flexible(
                                      child: Text(
                                        'Subs',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandForestGreen,
                                        ),
                                      ),
                                    ),
                                  Icon(
                                    _isCategoryRailOpen
                                        ? Icons.chevron_left_rounded
                                        : Icons.chevron_right_rounded,
                                    size: 20,
                                    color: AppColors.brandForestGreen,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: _isCategoryRailOpen
                                ? ListView(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    children: [
                                      _CategoryRailTile(
                                        key: const Key('category_rail_all'),
                                        label: 'All',
                                        subLabel: '${categoryProducts.length}',
                                        icon: Icons.grid_view_rounded,
                                        isSelected:
                                            _selectedSubCategory == null,
                                        addedCount: categoryProducts
                                            .where(
                                              (p) =>
                                                  (_quantities[p.id] ?? 0) > 0,
                                            )
                                            .length,
                                        onTap: () => setState(
                                          () => _selectedSubCategory = null,
                                        ),
                                      ),
                                      for (final subCat in subCategories)
                                        _CategoryRailTile(
                                          key: Key('category_rail_$subCat'),
                                          label: subCat,
                                          subLabel:
                                              '${categoryProducts.where((p) => p.subCategory == subCat).length}',
                                          icon:
                                              iconForProductCategory(subCat),
                                          isSelected:
                                              _selectedSubCategory == subCat,
                                          addedCount: categoryProducts
                                              .where(
                                                (p) =>
                                                    p.subCategory == subCat &&
                                                    (_quantities[p.id] ?? 0) >
                                                        0,
                                              )
                                              .length,
                                          onTap: () => setState(
                                            () =>
                                                _selectedSubCategory = subCat,
                                          ),
                                        ),
                                    ],
                                  )
                                : InkWell(
                                    onTap: () => setState(
                                      () => _isCategoryRailOpen = true,
                                    ),
                                    child: const Center(
                                      child: RotatedBox(
                                        quarterTurns: 3,
                                        child: Text(
                                          'Categories',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.brandForestGreen,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                    ],
                  ),
                ),

                // Right Product List Pane
                Expanded(
                  child: Column(
                    children: [
                      // Search & filter bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                        child: Column(
                          children: [
                            Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.colorBgContainer,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusSm),
                                border:
                                    Border.all(color: AppColors.colorBorder),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.search_rounded,
                                    size: 17,
                                    color: AppColors.brandGoldDeep,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: TextField(
                                      key: const Key('take_order_search_input'),
                                      controller: _searchController,
                                      onChanged: (val) => setState(
                                        () => _searchQuery = val.trim(),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.colorText,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: 'Search product or SKU',
                                        hintStyle: TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.colorTextQuaternary,
                                        ),
                                        isDense: true,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_searchQuery.isNotEmpty)
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 30,
                                        minHeight: 30,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: AppColors.colorTextTertiary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 30,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _QuickFilterChip(
                                    label: 'All (${allProducts.length})',
                                    selected:
                                        _quickFilter == _ProductQuickFilter.all,
                                    onTap: () => setState(
                                      () =>
                                          _quickFilter = _ProductQuickFilter.all,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _QuickFilterChip(
                                    label: 'In Stock',
                                    selected: _quickFilter ==
                                        _ProductQuickFilter.inStock,
                                    onTap: () => setState(
                                      () => _quickFilter =
                                          _ProductQuickFilter.inStock,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _QuickFilterChip(
                                    label: '${selectedItems.length} added',
                                    selected: _quickFilter ==
                                        _ProductQuickFilter.added,
                                    onTap: () => setState(
                                      () => _quickFilter =
                                          _ProductQuickFilter.added,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: visibleProducts.isEmpty
                            ? const SingleChildScrollView(
                                padding: EdgeInsets.all(12),
                                child: AntCard(
                                  borderRadius: 12,
                                  child: AntEmptyState(
                                    description: 'No matching products found',
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  4,
                                  10,
                                  16,
                                ),
                                itemCount: visibleProducts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final product = visibleProducts[index];
                                  final qty = _quantities[product.id] ?? 0;
                                  final lowestLimit =
                                      service.lowestPriceLimitForProduct(
                                    product,
                                    customer.tier,
                                  );
                                  final rate = _customRates[product.id] ??
                                      product.sellingPrice;
                                  return CatalogProductCard(
                                    product: product,
                                    customerTier: customer.tier,
                                    quantity: qty,
                                    rate: rate,
                                    lowestAllowedRate: lowestLimit,
                                    showSku: service.settings.showSkuCodes,
                                    onQuantityChanged: (newQty) =>
                                        _setProductQuantity(product.id, newQty),
                                    onRateChanged: (newRate) {
                                      setState(() {
                                        _customRates[product.id] = newRate;
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky bottom summary + Mark Order bar
          _OrderSummaryBottomBar(
            itemCount: selectedItems.length,
            totalQty: totalUnits,
            grandTotal: grandTotal,
            gstAmount: totalGst,
            isBlurredLocked: isBlockedByPriceLimit,
            onMarkOrder: () => _markOrderForReview(service),
          ),
        ],
      ),
          if (_isCategoryPickerOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isCategoryPickerOpen = false),
                child: Container(color: Colors.black45),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Material(
                color: AppColors.colorBgContainer,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  child: SearchableCategorySection(
                    title: 'All Categories',
                    titleStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorTextSecondary,
                    ),
                    categories: categories,
                    selectedCategory: activeCategory,
                    onCategoryTap: (cat) {
                      setState(() {
                        _selectedCategory = cat;
                        _selectedSubCategory = null;
                        _isCategoryPickerOpen = false;
                      });
                    },
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryRailTile extends StatelessWidget {
  const _CategoryRailTile({
    super.key,
    required this.label,
    required this.subLabel,
    required this.icon,
    required this.isSelected,
    required this.addedCount,
    required this.onTap,
  });

  final String label;
  final String subLabel;
  final IconData icon;
  final bool isSelected;
  final int addedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            color: isSelected
                ? AppColors.brandGoldSurface
                : Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? AppColors.brandForestGreen
                            : AppColors.colorBgLayout,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandGold
                              : AppColors.brandGoldBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        size: 20,
                        color: isSelected
                            ? AppColors.brandGoldLight
                            : AppColors.brandForestGreen,
                      ),
                    ),
                    if (addedCount > 0)
                      Positioned(
                        top: -3,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandGold,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '$addedCount',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkForestGreen,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.brandForestGreen
                        : AppColors.colorText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$subLabel items',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.colorTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: 8,
              bottom: 8,
              right: 0,
              child: Container(
                width: 3.5,
                decoration: BoxDecoration(
                  color: AppColors.brandForestGreen,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandForestGreen
              : AppColors.colorBgContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.brandForestGreen
                : AppColors.brandGoldBorder,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.colorText,
          ),
        ),
      ),
    );
  }
}

class _OrderSummaryBottomBar extends StatelessWidget {
  const _OrderSummaryBottomBar({
    required this.itemCount,
    required this.totalQty,
    required this.grandTotal,
    required this.gstAmount,
    required this.isBlurredLocked,
    required this.onMarkOrder,
  });

  final int itemCount;
  final int totalQty;
  final double grandTotal;
  final double gstAmount;
  final bool isBlurredLocked;
  final VoidCallback onMarkOrder;

  @override
  Widget build(BuildContext context) {
    final markOrderButton = SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: isBlurredLocked ? null : onMarkOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandForestGreen,
          disabledBackgroundColor: AppColors.brandForestGreen,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 18,
              color: AppColors.brandGoldLight,
            ),
            SizedBox(width: 8),
            Text(
              'Mark Order',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.colorBgContainer,
        border: Border(
          top: BorderSide(color: AppColors.colorBorderSecondary),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isBlurredLocked)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    AntTag(
                      label: 'Lowest Price Alert',
                      tone: AntTagTone.error,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Price below Tier limit — raise rate to unlock Mark Order',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorError,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$itemCount items · Qty $totalQty',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.colorTextTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.formatCurrency(grandTotal),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.colorText,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'incl. GST ${AppFormatters.formatCurrency(gstAmount)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (isBlurredLocked)
                  ClipRRect(
                    key: const Key('mark_order_blurred'),
                    borderRadius: BorderRadius.circular(10),
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                      child: Opacity(
                        opacity: 0.45,
                        child: AbsorbPointer(child: markOrderButton),
                      ),
                    ),
                  )
                else
                  markOrderButton,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
