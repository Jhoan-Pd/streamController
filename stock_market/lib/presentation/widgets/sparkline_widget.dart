/// sparkline_widget.dart
///
/// Gradient-filled sparkline with smooth curves and pulsing endpoint dot.
/// Uses CustomPainter for line + gradient fill, wrapped in RepaintBoundary.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import 'pulsing_dot_widget.dart';

class SparklineWidget extends StatelessWidget {
  final List<double> prices;
  final bool isGaining;

  const SparklineWidget({
    super.key,
    required this.prices,
    required this.isGaining,
  });

  @override
  Widget build(BuildContext context) {
    if (prices.length < 2) return const SizedBox.shrink();

    final color = isGaining ? AppConstants.gainColor : AppConstants.lossColor;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _SparklinePainter(prices: prices, lineColor: color),
            size: Size.infinite,
          ),
        ),
        // Pulsing dot at endpoint
        Positioned(
          right: -4,
          bottom: _endpointY(),
          child: PulsingDotWidget(color: color),
        ),
      ],
    );
  }

  double _endpointY() {
    if (prices.length < 2) return 0;
    final minP = prices.reduce((a, b) => a < b ? a : b);
    final maxP = prices.reduce((a, b) => a > b ? a : b);
    final range = maxP - minP;
    if (range == 0) return 26; // middle
    return ((prices.last - minP) / range) * 44;
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> prices;
  final Color lineColor;

  _SparklinePainter({required this.prices, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (prices.length < 2) return;

    final minP = prices.reduce((a, b) => a < b ? a : b);
    final maxP = prices.reduce((a, b) => a > b ? a : b);
    final range = maxP - minP == 0 ? 1.0 : maxP - minP;

    final path = Path();
    for (int i = 0; i < prices.length; i++) {
      final x = (i / (prices.length - 1)) * size.width;
      final y = size.height - ((prices[i] - minP) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = ((i - 1) / (prices.length - 1)) * size.width;
        final prevY =
            size.height - ((prices[i - 1] - minP) / range) * size.height;
        final cx = (prevX + x) / 2;
        path.cubicTo(cx, prevY, cx, y, x, y);
      }
    }

    // Gradient fill
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.4),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Line
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Endpoint circles
    final lastX = size.width;
    final lastY = size.height - ((prices.last - minP) / range) * size.height;
    canvas.drawCircle(Offset(lastX, lastY), 4, Paint()..color = lineColor);
    canvas.drawCircle(Offset(lastX, lastY), 2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.prices != prices || old.lineColor != lineColor;
}
