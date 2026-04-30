/// portfolio_summary_widget.dart
///
/// Displays the portfolio total value, P&L, and individual holdings.
/// Listens to PortfolioController's stream — ZERO business logic.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/portfolio_model.dart';

class PortfolioSummaryWidget extends StatelessWidget {
  final PortfolioSnapshot snapshot;

  const PortfolioSummaryWidget({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final pnlColor =
        snapshot.isProfit ? AppConstants.gainColor : AppConstants.lossColor;
    final pnlIcon =
        snapshot.isProfit ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppConstants.surfaceColor,
            AppConstants.cardBackground,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pnlColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Portfolio Value',
            style: TextStyle(
              color: AppConstants.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${snapshot.totalValue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppConstants.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          // P&L row
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: pnlColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(pnlIcon, size: 16, color: pnlColor),
                const SizedBox(width: 4),
                Text(
                  '${snapshot.isProfit ? "+" : ""}'
                  '\$${snapshot.totalProfitLoss.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: pnlColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '(${snapshot.isProfit ? "+" : ""}'
                  '${snapshot.totalProfitLossPercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: pnlColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Cost basis: \$${snapshot.totalCost.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppConstants.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
