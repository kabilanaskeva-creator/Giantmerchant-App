import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Replicates Ant Design's `Empty.PRESENTED_IMAGE_SIMPLE` open-inbox graphic
/// and muted description text shown on the Day-by-day empty state.
class AntEmptyState extends StatelessWidget {
  const AntEmptyState({
    super.key,
    required this.description,
    this.padding = const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
  });

  final String description;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 64,
              height: 44,
              child: CustomPaint(
                painter: _AntSimpleInboxPainter(),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.colorTextTertiary,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AntSimpleInboxPainter extends CustomPainter {
  const _AntSimpleInboxPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = AppColors.emptyShadow
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.80,
        height: h * 0.18,
      ),
      shadowPaint,
    );

    final strokePaint = Paint()
      ..color = AppColors.emptyStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round;

    final topFill = Paint()
      ..color = AppColors.emptyFillLight
      ..style = PaintingStyle.fill;

    final frontFill = Paint()
      ..color = AppColors.emptyFillMid
      ..style = PaintingStyle.fill;

    final topPath = Path()
      ..moveTo(w * 0.19, h * 0.14)
      ..lineTo(w * 0.81, h * 0.14)
      ..lineTo(w * 0.90, h * 0.43)
      ..lineTo(w * 0.10, h * 0.43)
      ..close();

    canvas.drawPath(topPath, topFill);
    canvas.drawPath(topPath, strokePaint);

    final frontPath = Path()
      ..moveTo(w * 0.10, h * 0.43)
      ..lineTo(w * 0.36, h * 0.43)
      ..arcToPoint(
        Offset(w * 0.64, h * 0.43),
        radius: Radius.circular(w * 0.14),
        clockwise: false,
      )
      ..lineTo(w * 0.90, h * 0.43)
      ..lineTo(w * 0.85, h * 0.80)
      ..quadraticBezierTo(w * 0.84, h * 0.84, w * 0.79, h * 0.84)
      ..lineTo(w * 0.21, h * 0.84)
      ..quadraticBezierTo(w * 0.16, h * 0.84, w * 0.15, h * 0.80)
      ..close();

    canvas.drawPath(frontPath, frontFill);
    canvas.drawPath(frontPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
