import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/customer_model.dart';

enum AntTagTone { gold, success, info, warning, neutral, error }

/// Ant Design semantic pill tag for tiers, order statuses, and categories.
class AntTag extends StatelessWidget {
  const AntTag({
    super.key,
    required this.label,
    this.tone = AntTagTone.neutral,
    this.fontSize = 11,
  });

  final String label;
  final AntTagTone tone;
  final double fontSize;

  static AntTagTone toneForTier(CustomerTier tier) {
    switch (tier) {
      case CustomerTier.tier1:
        return AntTagTone.success;
      case CustomerTier.tier2:
        return AntTagTone.info;
      case CustomerTier.tier3:
        return AntTagTone.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color text;

    switch (tone) {
      case AntTagTone.gold:
        bg = AppColors.brandGoldSurface;
        border = AppColors.brandGoldBorder;
        text = AppColors.brandGoldDeep;
      case AntTagTone.success:
        bg = AppColors.colorSuccessBg;
        border = AppColors.colorSuccessBorder;
        text = AppColors.colorSuccess;
      case AntTagTone.info:
        bg = AppColors.colorInfoBg;
        border = const Color(0xFF91CAFF);
        text = AppColors.colorInfo;
      case AntTagTone.warning:
        bg = AppColors.colorWarningBg;
        border = AppColors.colorWarningBorder;
        text = AppColors.brandGoldDeep;
      case AntTagTone.error:
        bg = AppColors.colorErrorBg;
        border = AppColors.colorErrorBorder;
        text = AppColors.colorError;
      case AntTagTone.neutral:
        bg = AppColors.colorBgLayout;
        border = AppColors.colorBorder;
        text = AppColors.colorTextSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
