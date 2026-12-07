import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../models/payment_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';

/// Displays collected payment receipts recorded against invoices.
class CollectedPaymentsScreen extends StatelessWidget {
  const CollectedPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final payments = service.payments;
    final totalCollected = payments.fold<double>(
      0.0,
      (sum, p) => sum + p.amount,
    );

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'Collected Payments',
        showLogo: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            AntCard(
              borderRadius: AppSpacing.radiusLg,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.colorSuccessBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: AppColors.colorSuccess,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppFormatters.formatCurrency(totalCollected),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorSuccess,
                          ),
                        ),
                        Text(
                          '${payments.length} ${payments.length == 1 ? 'receipt' : 'receipts'} recorded',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: payments.isEmpty
                  ? const AntCard(
                      borderRadius: AppSpacing.radiusXl,
                      child: AntEmptyState(
                        description: 'No payment collections recorded yet',
                      ),
                    )
                  : ListView.separated(
                      itemCount: payments.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final p = payments[index];
                        return AntCard(
                          borderRadius: AppSpacing.radiusLg,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.customer.shopName,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.colorText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${p.receiptNumber} • ${AppFormatters.formatReadableDate(p.collectedAt)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.colorTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.formatCurrency(p.amount),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.colorSuccess,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  AntTag(
                                    label: p.mode.label,
                                    tone: AntTagTone.success,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
