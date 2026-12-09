// import 'package:flutter/material.dart';
// import '../../core/constants/app_colors.dart';

// /// Decorative outlined gold diamond-lattice pattern overlaid on Forest Green
// /// surfaces (Login, Splash, Top Navigation Bar, and Hero Banner).
// class GoldDiamondPattern extends StatelessWidget {
//   const GoldDiamondPattern({
//     super.key,
//     this.opacity = 0.22,
//     this.cellSize = 28.0,
//     this.diamondRadius = 9.5,
//     this.showTopHairline = false,
//   });

//   final double opacity;
//   final double cellSize;
//   final double diamondRadius;
//   final bool showTopHairline;

//   @override
//   Widget build(BuildContext context) {
//     return IgnorePointer(
//       child: ClipRect(
//         child: CustomPaint(
//           painter: _GoldDiamondPainter(
//             color: AppColors.brandGold.withValues(alpha: opacity),
//             hairlineColor: AppColors.brandGold.withValues(alpha: 0.45),
//             cellSize: cellSize,
//             diamondRadius: diamondRadius,
//             showTopHairline: showTopHairline,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _GoldDiamondPainter extends CustomPainter {
//   const _GoldDiamondPainter({
//     required this.color,
//     required this.hairlineColor,
//     required this.cellSize,
//     required this.diamondRadius,
//     required this.showTopHairline,
//   });

//   final Color color;
//   final Color hairlineColor;
//   final double cellSize;
//   final double diamondRadius;
//   final bool showTopHairline;

//   @override
//   void paint(Canvas canvas, Size size) {
//     if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) {
//       return;
//     }
//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.0;

//     if (showTopHairline) {
//       final linePaint = Paint()
//         ..color = hairlineColor
//         ..strokeWidth = 1.0;
//       canvas.drawLine(
//         const Offset(0, 4),
//         Offset(size.width, 4),
//         linePaint,
//       );
//     }

//     final startY = showTopHairline ? 18.0 : cellSize / 2;
//     for (double y = startY; y < size.height + diamondRadius; y += cellSize) {
//       for (double x = cellSize / 2; x < size.width + diamondRadius; x += cellSize) {
//         final path = Path()
//           ..moveTo(x, y - diamondRadius)
//           ..lineTo(x + diamondRadius, y)
//           ..lineTo(x, y + diamondRadius)
//           ..lineTo(x - diamondRadius, y)
//           ..close();
//         canvas.drawPath(path, paint);
//       }
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _GoldDiamondPainter oldDelegate) {
//     return oldDelegate.color != color ||
//         oldDelegate.cellSize != cellSize ||
//         oldDelegate.diamondRadius != diamondRadius ||
//         oldDelegate.showTopHairline != showTopHairline;
//   }
// }
