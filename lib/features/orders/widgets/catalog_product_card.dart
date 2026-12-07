import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../models/product_model.dart';
import '../../../shared/components/ant_tag.dart';

/// Product card matching the inline catalog item design with thumbnail,
/// SKU/MRP, tier pricing badge, stock status, quantity stepper, editable Rate,
/// and red lowest-price limit validation alert tag.
class CatalogProductCard extends StatefulWidget {
  const CatalogProductCard({
    super.key,
    required this.product,
    required this.customerTier,
    required this.quantity,
    required this.rate,
    required this.lowestAllowedRate,
    required this.onQuantityChanged,
    required this.onRateChanged,
    this.showSku = true,
  });

  final ProductModel product;
  final CustomerTier customerTier;
  final int quantity;
  final double rate;
  final double lowestAllowedRate;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<double> onRateChanged;
  final bool showSku;

  @override
  State<CatalogProductCard> createState() => _CatalogProductCardState();
}

class _CatalogProductCardState extends State<CatalogProductCard> {
  late final TextEditingController _rateController;
  final FocusNode _rateFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _rateController = TextEditingController(
      text: widget.rate.toStringAsFixed(2),
    );
  }

  @override
  void didUpdateWidget(covariant CatalogProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_rateFocusNode.hasFocus &&
        (oldWidget.rate != widget.rate ||
            oldWidget.customerTier != widget.customerTier)) {
      _rateController.text = widget.rate.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _rateController.dispose();
    _rateFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.quantity > 0;
    final hasDiscount =
        widget.product.unitPrice > widget.product.sellingPrice;
    final isBelowLimit = widget.rate < widget.lowestAllowedRate;

    final Color cardBg;
    final Color cardBorder;
    final double cardBorderWidth;
    if (isBelowLimit) {
      cardBg = AppColors.colorErrorBg;
      cardBorder = AppColors.colorError;
      cardBorderWidth = 1.3;
    } else if (isSelected) {
      cardBg = AppColors.brandGoldSurface;
      cardBorder = AppColors.brandGold;
      cardBorderWidth = 1.2;
    } else {
      cardBg = AppColors.colorBgContainer;
      cardBorder = AppColors.colorBorderSecondary;
      cardBorderWidth = 1.0;
    }

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: cardBorder,
          width: cardBorderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.colorBgLayout,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: AppColors.colorBorderSecondary),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_outlined,
              size: 18,
              color: AppColors.colorTextQuaternary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  widget.showSku
                      ? 'SKU: ${widget.product.sku} · MRP ${AppFormatters.formatCurrency(widget.product.mrp)}'
                      : 'MRP ${AppFormatters.formatCurrency(widget.product.mrp)}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 5,
                  runSpacing: 3,
                  children: [
                    AntTag(
                      label:
                          '${widget.customerTier.label} · ${AppFormatters.formatCurrency(widget.lowestAllowedRate)}',
                      tone: AntTag.toneForTier(widget.customerTier),
                      fontSize: 10,
                    ),
                    if (isBelowLimit)
                      const AntTag(
                        label: 'Lowest Price Alert',
                        tone: AntTagTone.error,
                        fontSize: 10,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final priceAndStock = Wrap(
                      spacing: 5,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppFormatters.formatCurrency(
                            widget.product.sellingPrice,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorText,
                          ),
                        ),
                        if (hasDiscount)
                          Text(
                            AppFormatters.formatCurrency(
                              widget.product.unitPrice,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.colorTextTertiary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          'Stock: ${widget.product.stockQuantity} ${widget.product.unit}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.colorSuccess,
                          ),
                        ),
                      ],
                    );

                    final stepper = _QuantityStepper(
                      quantity: widget.quantity,
                      onDecrement: widget.quantity > 0
                          ? () => widget.onQuantityChanged(widget.quantity - 1)
                          : null,
                      onIncrement: () =>
                          widget.onQuantityChanged(widget.quantity + 1),
                    );

                    if (constraints.maxWidth < 200) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          priceAndStock,
                          const SizedBox(height: 6),
                          stepper,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: priceAndStock),
                        const SizedBox(width: 6),
                        stepper,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      'Rate',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.colorTextTertiary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 78,
                      height: 28,
                      child: TextFormField(
                        key: ValueKey('rate_input_${widget.product.id}'),
                        controller: _rateController,
                        focusNode: _rateFocusNode,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (value) {
                          final trimmed = value.trim();
                          if (trimmed.isEmpty) {
                            widget.onRateChanged(0);
                            return;
                          }
                          final parsed = double.tryParse(trimmed);
                          if (parsed != null && parsed >= 0) {
                            widget.onRateChanged(parsed);
                          }
                        },
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isBelowLimit
                              ? AppColors.colorError
                              : AppColors.colorText,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          fillColor: AppColors.colorBgContainer,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: isBelowLimit
                                  ? AppColors.colorError
                                  : AppColors.colorBorder,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: isBelowLimit
                                  ? AppColors.colorError
                                  : AppColors.colorBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: isBelowLimit
                                  ? AppColors.colorError
                                  : AppColors.brandGold,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Lowest ${AppFormatters.formatCurrency(widget.lowestAllowedRate)} · ${widget.customerTier.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isBelowLimit) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 13,
                        color: AppColors.colorError,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Edited amount is below ${widget.customerTier.label} limit (${AppFormatters.formatCurrency(widget.lowestAllowedRate)})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.colorError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperSquareButton(
          icon: Icons.remove_rounded,
          onTap: onDecrement,
        ),
        Container(
          width: 34,
          height: 26,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: AppColors.colorBgContainer,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.colorBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            quantity.toString(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.colorText,
            ),
          ),
        ),
        _StepperSquareButton(
          icon: Icons.add_rounded,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class _StepperSquareButton extends StatelessWidget {
  const _StepperSquareButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.colorBgContainer,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.colorBorder),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 14,
            color: onTap != null
                ? AppColors.colorText
                : AppColors.colorTextQuaternary,
          ),
        ),
      ),
    );
  }
}
