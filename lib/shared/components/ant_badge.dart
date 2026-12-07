import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Ant Design notification count badge (e.g., red circular count over bell icon).
class AntBadge extends StatelessWidget {
  final Widget child;
  final int count;
  final Color badgeColor;
  final Color ringColor;

  const AntBadge({
    super.key,
    required this.child,
    required this.count,
    this.badgeColor = AppColors.colorError,
    this.ringColor = AppColors.brandForestGreen,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;

    final label = count > 99 ? '99+' : count.toString();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -4,
          right: -5,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ringColor, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
