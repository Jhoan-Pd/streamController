/// candlestick_chart_widget.dart
///
/// Professional OHLC candlestick chart with:
///   • Y-axis price labels + dashed grid lines
///   • X-axis timestamps every 3 candles
///   • Volume bars (bottom 25%)
///   • Touch tooltip showing OHLC + Vol + Time
///   • Current price highlighted dashed line
/// All drawn with CustomPainter. Wrapped in RepaintBoundary.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/candle_data.dart';

class CandlestickChartWidget extends StatefulWidget {
  final List<CandleData> candles;
  final double height;

  const CandlestickChartWidget({
    super.key,
    required this.candles,
    this.height = 300,
  });

  @override
  State<CandlestickChartWidget> createState() =>
      _CandlestickChartWidgetState();
}

class _CandlestickChartWidgetState extends State<CandlestickChartWidget> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.candles.length < 2) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text('Waiting for candle data...',
              style: TextStyle(color: AppConstants.textSecondary, fontSize: 12)),
        ),
      );
    }

    return GestureDetector(
      onTapDown: (details) {
        final chartLeft = 55.0;
        final chartRight = MediaQuery.of(context).size.width - 40;
        final candleW = (chartRight - chartLeft) / widget.candles.length;
        final idx =
            ((details.localPosition.dx - chartLeft) / candleW).floor();
        setState(() {
          _selectedIndex = idx.clamp(0, widget.candles.length - 1);
        });
      },
      onTapUp: (_) => setState(() => _selectedIndex = null),
      onTapCancel: () => setState(() => _selectedIndex = null),
      child: SizedBox(
        height: widget.height,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _CandlePainter(
              candles: widget.candles,
              selectedIndex: _selectedIndex,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  final List<CandleData> candles;
  final int? selectedIndex;

  _CandlePainter({required this.candles, this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    // Layout areas
    const yAxisW = 55.0;
    const xAxisH = 28.0;
    const pad = 8.0;
    final candleArea =
        Rect.fromLTRB(yAxisW, pad, size.width - pad, size.height * 0.70);
    final volumeArea = Rect.fromLTRB(
        yAxisW, size.height * 0.73, size.width - pad, size.height - xAxisH);

    // Price range
    double minP = double.infinity, maxP = double.negativeInfinity;
    double maxVol = 0;
    for (final c in candles) {
      if (c.low < minP) minP = c.low;
      if (c.high > maxP) maxP = c.high;
      if (c.volume > maxVol) maxVol = c.volume;
    }
    final range = maxP - minP;
    final padding = range * 0.1;
    final priceMin = minP - padding;
    final priceRange = range + padding * 2;
    if (priceRange == 0) return;

    final candleW = candleArea.width / candles.length;

    // ── Grid lines + Y-axis labels ──────────────────────────
    for (int i = 0; i <= 4; i++) {
      final frac = i / 4;
      final price = (maxP + padding) - frac * priceRange;
      final y = candleArea.top + frac * candleArea.height;
      _drawDashedLine(canvas, Offset(candleArea.left, y),
          Offset(candleArea.right, y), Colors.white12);
      _drawText(canvas, '\$${price.toStringAsFixed(1)}',
          Offset(0, y - 6), 10, Colors.white38);
    }

    // ── Divider between candles and volume ───────────────────
    canvas.drawLine(
      Offset(yAxisW, size.height * 0.715),
      Offset(size.width - pad, size.height * 0.715),
      Paint()..color = Colors.white10..strokeWidth = 0.5,
    );
    _drawText(canvas, 'Vol', Offset(4, volumeArea.top), 9, Colors.white38);

    // ── Draw candles + volume bars ───────────────────────────
    for (int i = 0; i < candles.length; i++) {
      final c = candles[i];
      final x = candleArea.left + candleW * i + candleW / 2;
      final color =
          c.isBullish ? AppConstants.gainColor : AppConstants.lossColor;

      // Candle wick
      final highY = candleArea.top +
          (1 - (c.high - priceMin) / priceRange) * candleArea.height;
      final lowY = candleArea.top +
          (1 - (c.low - priceMin) / priceRange) * candleArea.height;
      canvas.drawLine(
          Offset(x, highY), Offset(x, lowY), Paint()..color = color..strokeWidth = 1.0);

      // Candle body
      final openY = candleArea.top +
          (1 - (c.open - priceMin) / priceRange) * candleArea.height;
      final closeY = candleArea.top +
          (1 - (c.close - priceMin) / priceRange) * candleArea.height;
      final bodyTop = min(openY, closeY);
      final bodyH = (openY - closeY).abs().clamp(1.0, double.infinity);
      final bodyW = candleW * 0.6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - bodyW / 2, bodyTop, bodyW, bodyH),
          const Radius.circular(1),
        ),
        Paint()..color = color..style = PaintingStyle.fill,
      );

      // Volume bar
      if (maxVol > 0) {
        final barH = (c.volume / maxVol) * volumeArea.height;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
                x - bodyW / 2, volumeArea.bottom - barH, bodyW, barH),
            const Radius.circular(2),
          ),
          Paint()..color = color.withValues(alpha: 0.5),
        );
      }

      // X-axis labels (every 3 candles)
      if (i % 3 == 0) {
        final h = c.timestamp.hour.toString().padLeft(2, '0');
        final m = c.timestamp.minute.toString().padLeft(2, '0');
        _drawText(canvas, '$h:$m',
            Offset(x - 14, size.height - 18), 9, Colors.white38);
      }
    }

    // ── Current price line ──────────────────────────────────
    final currentPrice = candles.last.close;
    final curY = candleArea.top +
        (1 - (currentPrice - priceMin) / priceRange) * candleArea.height;
    _drawDashedLine(canvas, Offset(candleArea.left, curY),
        Offset(candleArea.right, curY), Colors.blue.withValues(alpha: 0.6),
        strokeWidth: 1.0);
    // Price label box
    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(candleArea.right - 58, curY - 9, 56, 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(labelRect, Paint()..color = Colors.blue.withValues(alpha: 0.8));
    _drawText(canvas, '\$${currentPrice.toStringAsFixed(2)}',
        Offset(candleArea.right - 55, curY - 6), 10, Colors.white);

    // ── Tooltip on selected candle ──────────────────────────
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < candles.length) {
      _drawTooltip(canvas, size, candles[selectedIndex!],
          candleArea.left + candleW * selectedIndex! + candleW / 2,
          candleArea);
    }
  }

  void _drawTooltip(Canvas canvas, Size size, CandleData c, double cx,
      Rect candleArea) {
    // Vertical line
    canvas.drawLine(Offset(cx, candleArea.top),
        Offset(cx, size.height - 28), Paint()..color = Colors.white24..strokeWidth = 1);

    // Tooltip box
    final boxW = 110.0;
    final boxH = 90.0;
    var boxX = cx + 10;
    if (boxX + boxW > size.width) boxX = cx - boxW - 10;
    final boxY = candleArea.top + 10;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(boxX, boxY, boxW, boxH),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFF2A2A3C));
    canvas.drawRRect(
        rect, Paint()..color = Colors.white24..style = PaintingStyle.stroke..strokeWidth = 1);

    final vol = c.volume >= 1000000
        ? '${(c.volume / 1000000).toStringAsFixed(1)}M'
        : '${(c.volume / 1000).toStringAsFixed(0)}K';
    final h = c.timestamp.hour.toString().padLeft(2, '0');
    final m = c.timestamp.minute.toString().padLeft(2, '0');
    final lines = [
      'O: \$${c.open.toStringAsFixed(2)}',
      'H: \$${c.high.toStringAsFixed(2)}',
      'L: \$${c.low.toStringAsFixed(2)}',
      'C: \$${c.close.toStringAsFixed(2)}',
      'Vol: $vol  $h:$m',
    ];
    for (int i = 0; i < lines.length; i++) {
      _drawText(canvas, lines[i],
          Offset(boxX + 8, boxY + 8 + i * 15.0), 10, Colors.white70);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Color color,
      {double strokeWidth = 0.5}) {
    const dashW = 4.0, gapW = 3.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final len = sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final steps = (len / (dashW + gapW)).floor();
    final ux = dx / len * (dashW + gapW);
    final uy = dy / len * (dashW + gapW);
    final ratio = dashW / (dashW + gapW);
    final paint = Paint()..color = color..strokeWidth = strokeWidth;
    for (int i = 0; i < steps; i++) {
      canvas.drawLine(
        Offset(start.dx + ux * i, start.dy + uy * i),
        Offset(start.dx + ux * i + ux * ratio, start.dy + uy * i + uy * ratio),
        paint,
      );
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, double fontSize,
      Color color) {
    final tp = TextPainter(
      text: TextSpan(
          text: text, style: TextStyle(color: color, fontSize: fontSize)),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CandlePainter old) =>
      old.candles != candles || old.selectedIndex != selectedIndex;
}
