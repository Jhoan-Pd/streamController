/// price_chart_widget.dart
///
/// Renders a mini sparkline chart using CustomPainter.
/// Receives pre-computed priceHistory and isGaining flag from the
/// stream; performs no business logic of its own (Rule 7).
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class PriceChartWidget extends StatelessWidget {
  final List<double> priceHistory;
  final bool isGaining;

  const PriceChartWidget({
    super.key,
    required this.priceHistory,
    required this.isGaining,
  });

  @override
  Widget build(BuildContext context) {
    if (priceHistory.length < 2) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: _SparklinePainter(
        prices: priceHistory,
        lineColor:
            isGaining ? AppConstants.gainColor : AppConstants.lossColor,
      ),
      size: Size.infinite,
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> prices;
  final Color lineColor;

  _SparklinePainter({required this.prices, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (prices.length < 2) return;

    final double minPrice = prices.reduce((a, b) => a < b ? a : b);
    final double maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final double range = maxPrice - minPrice;

    // If all prices are identical, draw a flat line in the middle.
    final double effectiveRange = range == 0 ? 1 : range;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.3),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < prices.length; i++) {
      final double x = (i / (prices.length - 1)) * size.width;
      final double y =
          size.height - ((prices[i] - minPrice) / effectiveRange) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        // Smooth curve between points.
        final prevX = ((i - 1) / (prices.length - 1)) * size.width;
        final prevY = size.height -
            ((prices[i - 1] - minPrice) / effectiveRange) * size.height;
        final controlX = (prevX + x) / 2;
        path.cubicTo(controlX, prevY, controlX, y, x, y);
        fillPath.cubicTo(controlX, prevY, controlX, y, x, y);
      }
    }

    // Close the fill path along the bottom.
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // Draw a dot on the last data point.
    final lastX = size.width;
    final lastY = size.height -
        ((prices.last - minPrice) / effectiveRange) * size.height;
    canvas.drawCircle(
      Offset(lastX, lastY),
      3,
      Paint()..color = lineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.prices != prices || oldDelegate.lineColor != lineColor;
  }
}
