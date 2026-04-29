/// stock_card_widget.dart
///
/// Displays a single stock as a card with ticker, company name, price,
/// change percentage, direction arrow, and a mini sparkline chart.
/// Contains ZERO business logic — all values arrive pre-computed from
/// the StockStreamController (Rule 7).
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import 'price_chart_widget.dart';

class StockCardWidget extends StatelessWidget {
  final StockModel stock;

  const StockCardWidget({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    final Color changeColor =
        stock.isGaining ? AppConstants.gainColor : AppConstants.lossColor;
    final IconData arrow =
        stock.isGaining ? Icons.arrow_upward : Icons.arrow_downward;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: changeColor.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: changeColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Top row: ticker + price + change ──────────────
            Row(
              children: [
                // Ticker badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: changeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    stock.ticker,
                    style: TextStyle(
                      color: changeColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Company name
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
                // Price
                Text(
                  '\$${stock.currentPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Bottom row: change badge + mini chart ─────────
            Row(
              children: [
                // Change percentage badge
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: changeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(arrow, size: 14, color: changeColor),
                      const SizedBox(width: 4),
                      Text(
                        '${stock.changePercent >= 0 ? "+" : ""}'
                        '${stock.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: changeColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Mini sparkline chart
                SizedBox(
                  width: 100,
                  height: 36,
                  child: PriceChartWidget(
                    priceHistory: stock.priceHistory,
                    isGaining: stock.isGaining,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
