/// market_summary_widget.dart
///
/// Displays market-wide summary: gainers/losers count, total stocks,
/// and highlights the current top gainer.
/// Contains ZERO business logic (Rule 7).
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';

class MarketSummaryWidget extends StatelessWidget {
  final Stream<List<StockModel>> stocksStream;
  final Stream<StockModel?> topGainerStream;

  const MarketSummaryWidget({
    super.key,
    required this.stocksStream,
    required this.topGainerStream,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StockModel>>(
      stream: stocksStream,
      builder: (context, snapshot) {
        // Rule 6 — handle all 3 states.
        if (snapshot.hasError) {
          return _buildError(snapshot.error.toString());
        }
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 120,
            child: Center(
              child:
                  CircularProgressIndicator(color: AppConstants.accentBlue),
            ),
          );
        }

        final stocks = snapshot.data!;
        final gainers = stocks.where((s) => s.isGaining).length;
        final losers = stocks.length - gainers;
        final topGainer = stocks.isNotEmpty
            ? stocks.reduce(
                (a, b) => a.changePercent >= b.changePercent ? a : b)
            : null;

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
            border: Border.all(
                color: AppConstants.accentBlue.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.analytics_outlined,
                      color: AppConstants.accentBlue, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Market Summary',
                    style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatBadge(
                      label: 'Gainers',
                      value: '$gainers',
                      color: AppConstants.gainColor,
                      icon: Icons.trending_up),
                  const SizedBox(width: 12),
                  _StatBadge(
                      label: 'Losers',
                      value: '$losers',
                      color: AppConstants.lossColor,
                      icon: Icons.trending_down),
                  const SizedBox(width: 12),
                  _StatBadge(
                      label: 'Total',
                      value: '${stocks.length}',
                      color: AppConstants.accentBlue,
                      icon: Icons.bar_chart),
                ],
              ),
              if (topGainer != null) ...[
                const SizedBox(height: 16),
                _buildTopGainer(topGainer),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopGainer(StockModel gainer) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppConstants.gainColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppConstants.gainColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events,
              color: AppConstants.gainColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Top Gainer',
                    style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text('${gainer.ticker} — ${gainer.companyName}',
                    style: const TextStyle(
                        color: AppConstants.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Text('+${gainer.changePercent.toStringAsFixed(2)}%',
              style: const TextStyle(
                  color: AppConstants.gainColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.lossColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppConstants.lossColor),
          const SizedBox(width: 12),
          Expanded(
              child: Text('Market data error: $message',
                  style: const TextStyle(color: AppConstants.lossColor))),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: const TextStyle(
                        color: AppConstants.textSecondary, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
