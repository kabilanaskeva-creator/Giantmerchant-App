import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_model.dart';
import '../../models/product_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';

/// Settings screen displaying Order Buffer rules followed by Product Pricing
/// lowest-price limitation tabs for Tier 1, Tier 2, and Tier 3 customers.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _invoiceLimitController;
  late final TextEditingController _balanceLimitController;
  bool _controllersInitialized = false;
  CustomerTier _selectedPricingTier = CustomerTier.tier1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controllersInitialized) {
      final settings = SalesScope.of(context).settings;
      _invoiceLimitController = TextEditingController(
        text: settings.maxOutstandingInvoice?.toString() ?? '',
      );
      _balanceLimitController = TextEditingController(
        text: settings.maxOutstandingBalance != null
            ? settings.maxOutstandingBalance!.toStringAsFixed(0)
            : '',
      );
      _controllersInitialized = true;
    }
  }

  @override
  void dispose() {
    _invoiceLimitController.dispose();
    _balanceLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final settings = service.settings;
    final customerCount = service.customers.length;
    final hasTierCustomizations =
        (settings.tierLowestPriceLimits[_selectedPricingTier]?.isNotEmpty ??
            false);

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'Settings',
        showLogo: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Buffer',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.colorText,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Stop new sales app orders for customers with too many outstanding orders',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.colorTextTertiary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            AntCard(
              borderRadius: 12,
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.brandGoldSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.brandGoldBorder,
                    width: 1,
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_rounded,
                      size: 22,
                      color: AppColors.colorWarning,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Outstanding orders = sent invoices with a balance due + sales orders not yet invoiced (Ordered / Out for delivery).',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.colorTextBody,
                              height: 1.45,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'The limit below applies to every customer. With a max of 3, a customer with 3 outstanding orders cannot get a 4th – the salesperson sees a notification and can send the order to Approvals → Sales Order Approvals.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.colorTextBody,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            AntCard(
              borderRadius: 12,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Text(
                          'Default limit – all customers',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Applies to all $customerCount customer(s)',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final invoiceControl = _BufferLimitControl(
                        switchKey: const Key('max_invoice_switch'),
                        label: 'Max outstanding invoice',
                        hintText: 'e.g. 3',
                        enabled: settings.enableMaxOutstandingInvoice,
                        controller: _invoiceLimitController,
                        onToggle: (val) {
                          service.updateSettings(
                            settings.copyWith(
                              enableMaxOutstandingInvoice: val,
                            ),
                          );
                        },
                        onChanged: (raw) {
                          final parsed = int.tryParse(raw.trim());
                          service.updateSettings(
                            settings.copyWith(
                              maxOutstandingInvoice: parsed,
                            ),
                          );
                        },
                      );

                      final balanceControl = _BufferLimitControl(
                        switchKey: const Key('max_balance_switch'),
                        label: 'Max outstanding balance',
                        hintText: '₹ e.g. 50000',
                        enabled: settings.enableMaxOutstandingBalance,
                        controller: _balanceLimitController,
                        onToggle: (val) {
                          service.updateSettings(
                            settings.copyWith(
                              enableMaxOutstandingBalance: val,
                            ),
                          );
                        },
                        onChanged: (raw) {
                          final parsed = double.tryParse(raw.trim());
                          service.updateSettings(
                            settings.copyWith(
                              maxOutstandingBalance: parsed,
                            ),
                          );
                        },
                      );

                      if (constraints.maxWidth >= 520) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: invoiceControl),
                            const SizedBox(width: 16),
                            Expanded(child: balanceControl),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          invoiceControl,
                          const SizedBox(height: 16),
                          balanceControl,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Product Pricing',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorText,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Set lowest allowed selling price limits per tier (Tier 1, Tier 2, Tier 3)',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.colorTextTertiary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasTierCustomizations)
                  TextButton(
                    onPressed: () {
                      service.resetProductLowestPrices(_selectedPricingTier);
                      AppFeedback.showMessage(
                        context,
                        '${_selectedPricingTier.label} limits reset to defaults.',
                        isSuccess: true,
                      );
                    },
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        color: AppColors.brandForestGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            AntCard(
              borderRadius: 12,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TierTabsBar(
                    selectedTier: _selectedPricingTier,
                    onSelect: (tier) =>
                        setState(() => _selectedPricingTier = tier),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      AntTag(
                        label: _selectedPricingTier.label,
                        tone: AntTag.toneForTier(_selectedPricingTier),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Lowest price floor enforced on orders for ${_selectedPricingTier.label} customers',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  ...service.products.map((product) {
                    final limit = service.lowestPriceLimitForProduct(
                      product,
                      _selectedPricingTier,
                    );
                    return _TierProductLimitRow(
                      key: ValueKey(
                        '${_selectedPricingTier.name}_${product.id}',
                      ),
                      product: product,
                      tier: _selectedPricingTier,
                      limit: limit,
                      onChanged: (val) => service.updateProductLowestPrice(
                        _selectedPricingTier,
                        product.id,
                        val,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierTabsBar extends StatelessWidget {
  const _TierTabsBar({
    required this.selectedTier,
    required this.onSelect,
  });

  final CustomerTier selectedTier;
  final ValueChanged<CustomerTier> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.colorBgLayout,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        children: CustomerTier.values.map((tier) {
          final isSelected = tier == selectedTier;
          return Expanded(
            child: GestureDetector(
              key: ValueKey('pricing_tab_${tier.name}'),
              onTap: () => onSelect(tier),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brandForestGreen
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  tier.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.brandGoldLight
                        : AppColors.colorTextSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TierProductLimitRow extends StatefulWidget {
  const _TierProductLimitRow({
    super.key,
    required this.product,
    required this.tier,
    required this.limit,
    required this.onChanged,
  });

  final ProductModel product;
  final CustomerTier tier;
  final double limit;
  final ValueChanged<double?> onChanged;

  @override
  State<_TierProductLimitRow> createState() => _TierProductLimitRowState();
}

class _TierProductLimitRowState extends State<_TierProductLimitRow> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatLimit(widget.limit));
  }

  @override
  void didUpdateWidget(covariant _TierProductLimitRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.limit != widget.limit) {
      _controller.text = _formatLimit(widget.limit);
    }
  }

  String _formatLimit(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.colorSplit),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.colorText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Price: ${AppFormatters.formatCurrency(widget.product.unitPrice)} / ${widget.product.unit} • SKU: ${widget.product.sku}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 112,
            height: 36,
            child: TextField(
              key: ValueKey('limit_input_${widget.tier.name}_${widget.product.id}'),
              controller: _controller,
              focusNode: _focusNode,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (raw) {
                final trimmed = raw.trim();
                if (trimmed.isEmpty) {
                  widget.onChanged(null);
                  return;
                }
                final parsed = double.tryParse(trimmed);
                if (parsed != null && parsed >= 0) {
                  widget.onChanged(parsed);
                }
              },
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.colorText,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.colorTextTertiary,
                  fontWeight: FontWeight.w600,
                ),
                hintText: 'Limit',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.colorBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.colorBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.brandGold,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BufferLimitControl extends StatelessWidget {
  const _BufferLimitControl({
    required this.switchKey,
    required this.label,
    required this.hintText,
    required this.enabled,
    required this.controller,
    required this.onToggle,
    required this.onChanged,
  });

  final Key switchKey;
  final String label;
  final String hintText;
  final bool enabled;
  final TextEditingController controller;
  final ValueChanged<bool> onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _AntPillSwitch(
              key: switchKey,
              value: enabled,
              onChanged: onToggle,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextHeading,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 13.5,
            color: enabled
                ? AppColors.colorText
                : AppColors.colorTextTertiary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontSize: 13.5,
              color: AppColors.colorTextQuaternary,
            ),
            filled: true,
            fillColor: enabled
                ? AppColors.colorBgContainer
                : AppColors.emptyFillLight,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              borderSide: const BorderSide(color: AppColors.colorSplit),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              borderSide: const BorderSide(
                color: AppColors.brandGold,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AntPillSwitch extends StatelessWidget {
  const _AntPillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 42,
          height: 22,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value
                ? AppColors.brandForestGreen
                : AppColors.colorTextQuaternary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
