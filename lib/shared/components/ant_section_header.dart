import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Section header pairing an Ant Design heading with an optional trailing control.
class AntSectionHeader extends StatelessWidget {
  const AntSectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.colorTextHeading,
            letterSpacing: -0.2,
          ),
        ),
        ?trailing,
      ],
    );
  }
}
