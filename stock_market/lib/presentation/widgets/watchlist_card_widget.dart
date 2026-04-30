/// watchlist_card_widget.dart
///
/// Displays a watchlisted stock with a remove button.
/// Contains ZERO business logic — all values arrive pre-computed.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';

class WatchlistCardWidget extends StatelessWidget {
  final StockModel stock;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const WatchlistCardWidget({
    super.key,
    required this.stock,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        stock.isGaining ? AppConstants.gainColor : AppConstants.lossColor;
    final arrow =
        stock.isGaining ? Icons.arrow_upward : Icons.arrow_downward;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppConstants.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            // Ticker badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                stock.ticker,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Company + price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.companyName,
                    style: const TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '\$${stock.currentPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(arrow, size: 14, color: color),
                      Text(
                        '${stock.changePercent >= 0 ? "+" : ""}${stock.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Remove button
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.star, color: AppConstants.warningYellow),
              tooltip: 'Remove from watchlist',
            ),
          ],
        ),
      ),
    );
  }
}
