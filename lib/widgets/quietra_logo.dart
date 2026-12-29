import 'package:flutter/material.dart';
import '../theme/quietra_theme.dart';

class QuietraLogo extends StatelessWidget {
  const QuietraLogo({
    super.key,
    this.size = 44,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final bgColor = onDark ? Colors.white.withAlpha(41) : QuietraColors.primary;
    final barColor = Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(
        painter: _SoundWavePainter(color: barColor),
      ),
    );
  }
}

class _SoundWavePainter extends CustomPainter {
  _SoundWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round;

    final heights = [0.28, 0.56, 0.38, 0.20];
    final xs = [0.26, 0.42, 0.58, 0.74];
    final cy = size.height / 2;

    for (var i = 0; i < heights.length; i++) {
      final half = size.height * heights[i] / 2;
      final x = size.width * xs[i];
      canvas.drawLine(Offset(x, cy - half), Offset(x, cy + half), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoundWavePainter oldDelegate) =>
      oldDelegate.color != color;
}
