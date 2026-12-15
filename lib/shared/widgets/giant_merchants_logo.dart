import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// Displays the Giant Merchants Food Products circular emblem with a
/// transparent background so dark green headers and hero surfaces show through.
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
        color: Colors.transparent,
        border: showGoldRing
            ? Border.all(
                color: AppColors.brandGold.withValues(alpha: 0.65),
                width: 1.0,
              )
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          AppStrings.logoAssetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.transparent,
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
