import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../models/invoice_model.dart';
import '../../../models/order_model.dart';
import '../../../shared/components/ant_tag.dart';

/// Highlighted gold-rimmed review card shown at the top of My Orders when
/// an order has been marked from New Sales Order (`Current order`).
class CurrentOrderCard extends StatelessWidget {
  const CurrentOrderCard({
    super.key,
    required this.stagedOrder,
    required this.onClear,
    required this.onAddItem,
    required this.onSaveAsDraft,
    required this.onPlaceOrder,
    this.limitViolationSummary,
    this.isSendingApproval = false,
    this.onSendForApproval,
    this.pendingInvoices = const [],
    this.outstandingForInvoice,
    this.onCollectInvoice,
  });

  final StagedOrderModel stagedOrder;
  final VoidCallback onClear;
  final VoidCallback onAddItem;
  final VoidCallback onSaveAsDraft;
  final VoidCallback onPlaceOrder;
  final String? limitViolationSummary;
  final bool isSendingApproval;
  final VoidCallback? onSendForApproval;
  final List<InvoiceModel> pendingInvoices;
  final double Function(InvoiceModel)? outstandingForInvoice;
  final ValueChanged<InvoiceModel>? onCollectInvoice;

  @override
  Widget build(BuildContext context) {
    final customer = stagedOrder.customer;
    final locationParts = [
      if (customer.address.isNotEmpty) customer.address,
      if (customer.city.isNotEmpty) customer.city,
    ].join(', ');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.brandGoldSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brandGoldBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 18,
                color: AppColors.colorTextBody,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Current order',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorText,
                  ),
                ),
              ),
              IconButton(
                key: const Key('clear_current_order_btn'),
                tooltip: 'Discard current order',
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: onClear,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppColors.colorError,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.brandGoldBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Text(
                  customer.shopName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AntTag(
                label: customer.tier.label,
                tone: AntTag.toneForTier(customer.tier),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(
                child: Text(
                  '${customer.customerCode} · ${customer.beat} · ${customer.phone}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: customer.phone));
                  AppFeedback.showMessage(
                    context,
                    'Copied ${customer.phone}',
                    isSuccess: true,
                  );
                },
                borderRadius: BorderRadius.circular(4),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: AppColors.brandForestGreen,
                  ),
                ),
              ),
            ],
          ),
          if (locationParts.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              locationParts,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.colorTextTertiary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(color: AppColors.brandGoldBorder),
          if (pendingInvoices.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.colorErrorBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.colorErrorBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${pendingInvoices.first.invoiceNumber} · ${AppFormatters.formatSlashDate(pendingInvoices.first.issuedAt)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.colorError,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(
                      outstandingForInvoice?.call(pendingInvoices.first) ??
                          pendingInvoices.first.amount,
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorError,
                    ),
                  ),
                  if (onCollectInvoice != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => onCollectInvoice!(pendingInvoices.first),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.currency_rupee_rounded,
                            size: 13,
                            color: AppColors.colorTextHeading,
                          ),
                          Text(
                            'Collect',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.colorTextHeading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...stagedOrder.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.product.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.colorText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AntTag(
                              label: item.product.stockQuantity > 0
                                  ? 'In stock'
                                  : 'Out of stock',
                              tone: item.product.stockQuantity > 0
                                  ? AntTagTone.success
                                  : AntTagTone.error,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.quantity} × ${AppFormatters.formatCurrency(item.effectiveRate)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppFormatters.formatCurrency(item.lineSubtotal),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: AppColors.brandGoldBorder),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${stagedOrder.items.length} items · Qty ${stagedOrder.totalQuantity} · incl. GST ${AppFormatters.formatCurrency(stagedOrder.totalGstAmount)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppFormatters.formatCurrency(stagedOrder.totalAmount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.colorText,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (limitViolationSummary != null && !stagedOrder.isApproved) ...[
            Container(
              key: const Key('current_order_limit_alert'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.colorErrorBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.colorErrorBorder),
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
                          'Order limit exceeded – this order needs approval',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorError,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          limitViolationSummary!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.colorError,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ] else if (stagedOrder.isApproved) ...[
            Container(
              key: const Key('current_order_approved_banner'),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.colorSuccessBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.colorSuccessBorder),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.colorSuccess,
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Order limit approved – you can now place this order.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.colorSuccess,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: onAddItem,
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 17,
                color: AppColors.colorText,
              ),
              label: const Text('Add Item'),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.colorBgContainer,
                foregroundColor: AppColors.colorText,
                side: const BorderSide(color: AppColors.colorBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (limitViolationSummary != null && !stagedOrder.isApproved)
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  key: const Key('send_for_approval_btn'),
                  onPressed: isSendingApproval ? null : onSendForApproval,
                  icon: isSendingApproval
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandDarkForestGreen,
                          ),
                        )
                      : const Icon(
                          Icons.send_outlined,
                          size: 16,
                          color: AppColors.brandDarkForestGreen,
                        ),
                  label: Text(
                    isSendingApproval
                        ? 'Sending for Approval...'
                        : 'Send for Approval',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandGold,
                    disabledBackgroundColor: AppColors.brandGoldSurface,
                    foregroundColor: AppColors.brandDarkForestGreen,
                    disabledForegroundColor: AppColors.brandDarkForestGreen,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: OutlinedButton(
                      onPressed: onSaveAsDraft,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.colorBgContainer,
                        foregroundColor: AppColors.colorText,
                        side: const BorderSide(color: AppColors.colorBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Save as Draft'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: onPlaceOrder,
                      icon: const Icon(
                        Icons.send_outlined,
                        size: 16,
                        color: AppColors.brandGoldLight,
                      ),
                      label: const Text('Place Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandForestGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
