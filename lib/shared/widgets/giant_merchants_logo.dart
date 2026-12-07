import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// Displays the official Giant Merchants Food Products circular gold-on-black logo.
class GiantMerchantsLogo extends StatelessWidget {
  const GiantMerchantsLogo({
    super.key,
    this.size = 48,
    this.showGoldRing = false,
  });

  final double size;
  final bool showGoldRing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.brandDarkForestGreen,
        border: showGoldRing
            ? Border.all(color: AppColors.brandGold, width: 1.2)
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          AppStrings.logoAssetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.brandDarkForestGreen,
              alignment: Alignment.center,
              child: Text(
                'GM',
                style: TextStyle(
                  color: AppColors.brandGoldLight,
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
