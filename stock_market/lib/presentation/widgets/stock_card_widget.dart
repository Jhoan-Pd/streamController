/// stock_card_widget.dart
///
/// Professional stock card with left color border, dual price display,
/// volume, trend badge, animated price counter, and gradient sparkline.
/// Contains ZERO business logic (Rule 7).
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/stock_stream_controller.dart';
import '../screens/detail_screen.dart';
import 'animated_price_widget.dart';
import 'sparkline_widget.dart';
import 'trend_badge_widget.dart';

class StockCardWidget extends StatelessWidget {
  final StockModel stock;
  final StockStreamController stockController;

  const StockCardWidget({
    super.key,
    required this.stock,
    required this.stockController,
  });

  @override
  Widget build(BuildContext context) {
    final Color priceColor =
        stock.isGaining ? AppConstants.gainColor : AppConstants.lossColor;
    final IconData arrow =
        stock.isGaining ? Icons.arrow_upward : Icons.arrow_downward;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailScreen(
            ticker: stock.ticker,
            stockController: stockController,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: priceColor, width: 4.0),
          ),
          boxShadow: [
            BoxShadow(
              color: priceColor.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(-2, 0),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Row 1: Ticker + Company + Price ─────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: priceColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      stock.ticker,
                      style: TextStyle(
                        color: priceColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      stock.companyName,
                      style: const TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedPriceWidget(
                    price: stock.currentPrice,
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ── Row 2: Change + Volume ─────────────────
              Row(
                children: [
                  Icon(arrow, size: 12, color: priceColor),
                  const SizedBox(width: 2),
                  Text(
                    '${stock.isGaining ? "+" : ""}${stock.absoluteChange.toStringAsFixed(2)}',
                    style: TextStyle(color: priceColor, fontSize: 13),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '(${stock.changePercent.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      color: priceColor.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Vol: ${stock.formattedVolume}',
                    style: const TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ── Row 3: Trend badge + Sparkline ─────────
              Row(
                children: [
                  TrendBadgeWidget(badge: stock.trendBadge),
                  const Spacer(),
                  SizedBox(
                    width: 100,
                    height: 52,
                    child: SparklineWidget(
                      prices: stock.priceHistory,
                      isGaining: stock.isGaining,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
