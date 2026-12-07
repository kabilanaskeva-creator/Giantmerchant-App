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
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/push_notification_banner.dart';
import '../customers/add_customer_screen.dart';
import 'my_orders_screen.dart';
import 'order_details_screen.dart';
import 'widgets/category_order_section.dart';
import 'widgets/customer_tier_dropdown.dart';

/// New Sales Order screen:
/// 1) Select Beat & searchable Customer (showing Tier 1, 2, 3 badges).
/// 2) As soon as a customer is selected, reveals the inline Tier banner,
///    SKU/product search, collapsible category product cards, and sticky Mark Order bar.
class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({
    super.key,
    this.initialCustomer,
    this.initialQuantities,
    this.initialCustomRates,
  });

  final CustomerModel? initialCustomer;
  final Map<String, int>? initialQuantities;
  final Map<String, double>? initialCustomRates;

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  String? _selectedBeat;
  CustomerModel? _selectedCustomer;
  final Map<String, int> _quantities = {};
  final Map<String, double> _customRates = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialCustomer != null) {
      _selectedBeat = widget.initialCustomer!.beat;
      _selectedCustomer = widget.initialCustomer;
    }
    if (widget.initialQuantities != null) {
      _quantities.addAll(widget.initialQuantities!);
    }
    if (widget.initialCustomRates != null) {
      _customRates.addAll(widget.initialCustomRates!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final beats = SalesScope.of(context).beats;
    if (_selectedBeat == null && beats.isNotEmpty) {
      _selectedBeat = beats.first;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddCustomer(String activeBeat) async {
    final created = await Navigator.of(context).push<CustomerModel>(
      MaterialPageRoute<CustomerModel>(
        builder: (_) => AddCustomerScreen(initialBeat: activeBeat),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _selectedBeat = created.beat;
        _selectedCustomer = created;
        _customRates.clear();
      });
    }
  }

  double _effectiveRateFor(
    SalesDataService service,
    ProductModel product,
    CustomerTier tier,
  ) {
    return _customRates[product.id] ?? product.sellingPrice;
  }

  List<OrderItemModel> _buildOrderItems(
    SalesDataService service,
    List<ProductModel> catalog,
    CustomerTier tier,
  ) {
    final items = <OrderItemModel>[];
    for (final product in catalog) {
      final qty = _quantities[product.id] ?? 0;
      if (qty > 0) {
        items.add(
          OrderItemModel(
            product: product,
            quantity: qty,
            unitRate: _effectiveRateFor(service, product, tier),
          ),
        );
      }
    }
    return items;
  }

  bool _hasPriceLimitViolation(
    SalesDataService service,
    CustomerTier tier,
  ) {
    for (final product in service.products) {
      final qty = _quantities[product.id] ?? 0;
      final hasCustomRate = _customRates.containsKey(product.id);
      if (qty > 0 || hasCustomRate) {
        final rate = _effectiveRateFor(service, product, tier);
        final lowest = service.lowestPriceLimitForProduct(product, tier);
        if (rate < lowest) {
          return true;
        }
      }
    }
    return false;
  }

  void _markOrderForReview(
    SalesDataService service,
    CustomerModel customer,
  ) {
    if (_hasPriceLimitViolation(service, customer.tier)) {
      AppFeedback.showMessage(
        context,
        'Cannot mark order: one or more prices are below the Tier limit.',
        isError: true,
      );
      return;
    }

    final items = _buildOrderItems(service, service.products, customer.tier);
    if (items.isEmpty) {
      AppFeedback.showMessage(
        context,
        'Add at least one product quantity before marking the order.',
        isError: true,
      );
      return;
    }

    service.stageCurrentOrder(
      customer: customer,
      items: items,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MyOrdersScreen()),
    );
  }

  void _submitOrder(
    SalesDataService service,
    CustomerModel customer,
    OrderStatus status,
  ) {
    if (status.isPlaced && _hasPriceLimitViolation(service, customer.tier)) {
      AppFeedback.showMessage(
        context,
        'Cannot mark order: one or more prices are below the Tier limit.',
        isError: true,
      );
      return;
    }

    final items = _buildOrderItems(service, service.products, customer.tier);
    if (items.isEmpty) {
      AppFeedback.showMessage(
        context,
        'Add at least one product quantity before marking the order.',
        isError: true,
      );
      return;
    }

    if (status.isPlaced) {
      final orderTotal = items.fold<double>(0.0, (s, i) => s + i.lineTotal);
      final bufferError =
          service.checkOrderBufferViolation(customer, orderTotal);
      if (bufferError != null) {
        AppFeedback.showMessage(
          context,
          bufferError,
          isError: true,
        );
        return;
      }
    }

    final order = service.createOrder(
      customer: customer,
      items: items,
      status: status,
    );

    if (status.isPlaced && service.settings.enableOrderAlerts) {
      PushNotificationBanner.show(
        context,
        title: 'Order Placed Successfully',
        message:
            '${order.orderNumber} · ${customer.shopName} · ${AppFormatters.formatCurrency(order.totalAmount)}',
        onTap: () {
          final nav = GiantMerchantsApp.navigatorKey.currentState;
          if (nav == null) return;
          nav.push(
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
      final verb =
          status == OrderStatus.draft ? 'saved as draft' : 'marked successfully';
      AppFeedback.showMessage(
        context,
        'Order ${order.orderNumber} $verb.',
        isSuccess: true,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final beats = service.beats;
    final activeBeat =
        (_selectedBeat != null && beats.contains(_selectedBeat))
            ? _selectedBeat!
            : (beats.isNotEmpty ? beats.first : 'TARAMANI -1');
    final beatCustomers = service.customersInBeat(activeBeat);

    final effectiveCustomer =
        (_selectedCustomer != null && beatCustomers.contains(_selectedCustomer))
            ? _selectedCustomer
            : null;

    final filteredProducts = service.products.where((p) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();

    final Map<String, List<ProductModel>> groupedCategories = {};
    for (final product in filteredProducts) {
      groupedCategories.putIfAbsent(product.category, () => []).add(product);
    }

    final selectedItems = effectiveCustomer == null
        ? const <OrderItemModel>[]
        : _buildOrderItems(
            service,
            service.products,
            effectiveCustomer.tier,
          );
    final isBlockedByPriceLimit = effectiveCustomer != null &&
        _hasPriceLimitViolation(service, effectiveCustomer.tier);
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

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: 'New Sales Order',
        showLogo: false,
        actions: effectiveCustomer != null && totalUnits > 0
            ? [
                TextButton(
                  onPressed: () => _submitOrder(
                    service,
                    effectiveCustomer,
                    OrderStatus.draft,
                  ),
                  child: const Text(
                    'Save Draft',
                    style: TextStyle(
                      color: AppColors.brandGoldLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Beat',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    key: ValueKey(activeBeat),
                    initialValue: activeBeat,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.colorTextQuaternary,
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                    ),
                    items: beats.map((beat) {
                      final count = service.customersInBeat(beat).length;
                      return DropdownMenuItem<String>(
                        value: beat,
                        child: Text(
                          '$beat ($count)',
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.colorText,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedBeat = value;
                        _selectedCustomer = null;
                        _quantities.clear();
                        _customRates.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Customer',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  CustomerTierDropdown(
                    beat: activeBeat,
                    customers: beatCustomers,
                    selectedCustomer: effectiveCustomer,
                    onCustomerSelected: (customer) {
                      setState(() {
                        _selectedCustomer = customer;
                        _customRates.clear();
                      });
                    },
                  ),
                  if (effectiveCustomer != null) ...[
                    if (!effectiveCustomer.hasTier) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.colorErrorBg,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppColors.colorErrorBorder),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.colorError,
                              size: 19,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Orders cannot be taken yet',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'This customer is not in any tier – ask the office to add them.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFFB91C1C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (service
                        .checkOrderBufferDetail(effectiveCustomer, grandTotal)
                        .isExceeded) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('new_order_limit_exceeded_banner'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.colorErrorBg,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppColors.colorErrorBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.cancel_rounded,
                              color: AppColors.colorError,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Order limit exceeded',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    service
                                        .checkOrderBufferDetail(
                                          effectiveCustomer,
                                          grandTotal,
                                        )
                                        .summaryWithHint,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      color: Color(0xFF7F1D1D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        AntTag(
                          label: effectiveCustomer.hasTier
                              ? effectiveCustomer.tier.label
                              : 'No tier',
                          tone: effectiveCustomer.hasTier
                              ? AntTag.toneForTier(effectiveCustomer.tier)
                              : AntTagTone.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            effectiveCustomer.hasTier
                                ? effectiveCustomer.tier.pricingNotice
                                : 'No tier assigned',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.colorTextTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => _openAddCustomer(activeBeat),
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                      child: Text(
                        '+ Add new customer',
                        style: TextStyle(
                          color: AppColors.brandGoldDeep,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  if (effectiveCustomer == null) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          AppFeedback.showMessage(
                            context,
                            'Please select a customer in $activeBeat first.',
                            isError: true,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandGoldLight,
                          foregroundColor: AppColors.brandBlack,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 19,
                              color: AppColors.brandBlack,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Take Order',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 14),
                    _AntSearchBox(
                      controller: _searchController,
                      onChanged: (val) =>
                          setState(() => _searchQuery = val.trim()),
                    ),
                    const SizedBox(height: 14),
                    ...groupedCategories.entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: CategoryOrderSection(
                          categoryName: entry.key,
                          products: entry.value,
                          customerTier: effectiveCustomer.tier,
                          quantities: _quantities,
                          customRates: _customRates,
                          lowestPriceForProduct: (product) =>
                              service.lowestPriceLimitForProduct(
                            product,
                            effectiveCustomer.tier,
                          ),
                          showSku: service.settings.showSkuCodes,
                          initiallyExpanded:
                              entry.key == groupedCategories.keys.first ||
                                  _searchQuery.isNotEmpty,
                          onQuantityChanged: (product, newQty) {
                            setState(() {
                              if (newQty <= 0) {
                                _quantities.remove(product.id);
                              } else {
                                _quantities[product.id] = newQty;
                              }
                            });
                          },
                          onRateChanged: (product, newRate) {
                            setState(() {
                              _customRates[product.id] = newRate;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (effectiveCustomer != null)
            _OrderSummaryBottomBar(
              itemCount: selectedItems.length,
              totalQty: totalUnits,
              grandTotal: grandTotal,
              gstAmount: totalGst,
              isBlurredLocked: isBlockedByPriceLimit,
              onMarkOrder: () => _markOrderForReview(
                service,
                effectiveCustomer,
              ),
            ),
        ],
      ),
    );
  }
}

class _AntSearchBox extends StatelessWidget {
  const _AntSearchBox({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.colorBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.colorText,
              ),
              decoration: const InputDecoration(
                hintText: 'Search product or SKU',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: AppColors.colorTextQuaternary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.colorBorder),
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.search_rounded,
              size: 19,
              color: AppColors.colorTextSecondary,
            ),
          ),
        ],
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
          backgroundColor: AppColors.brandGoldLight,
          disabledBackgroundColor: AppColors.brandGoldLight,
          foregroundColor: AppColors.brandBlack,
          disabledForegroundColor: AppColors.brandBlack,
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
              color: AppColors.brandBlack,
            ),
            SizedBox(width: 8),
            Text(
              'Mark Order',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.brandBlack,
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
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const AntTag(
                      label: 'Lowest Price Alert',
                      tone: AntTagTone.error,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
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
