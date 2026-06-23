import 'package:flutter/material.dart';

class IslamicPatternBackground extends StatelessWidget {
  final Widget child;

  const IslamicPatternBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final patternColor = isDark
        ? const Color(0xFF1A2420).withValues(alpha: 0.5)
        : const Color(0xFFE8EDEA);

    return Container(
      color: backgroundColor,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _IslamicPatternPainter(color: patternColor),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  final Color color;

  _IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    const double spacing = 60.0;
    final int horizontalCount = (size.width / spacing).ceil() + 1;
    final int verticalCount = (size.height / spacing).ceil() + 1;

    for (int i = -1; i < horizontalCount; i++) {
      for (int j = -1; j < verticalCount; j++) {
        final double cx = i * spacing + (j % 2 == 0 ? 0 : spacing / 2);
        final double cy = j * spacing;
        canvas.drawCircle(Offset(cx, cy), spacing * 0.65, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
