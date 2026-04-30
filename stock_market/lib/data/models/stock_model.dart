/// stock_model.dart
///
/// Immutable data class for a single stock. Includes OHLC, price history,
/// absoluteChange, volume with formatter, and consecutiveTicks for trend
/// badge. All derived fields are pre-computed (Rule 7).
library;

import 'candle_data.dart';

enum TrendBadge { hot, falling, stable }

class StockModel {
  final String ticker;
  final String companyName;
  final double currentPrice;
  final double previousPrice;
  final double changePercent;
  final double absoluteChange;
  final DateTime lastUpdated;
  final List<double> priceHistory;
  final bool isGaining;
  final double open;
  final double high;
  final double low;
  final double close;
  final List<CandleData> candleHistory;
  final double simulatedVolume;
  final int consecutiveTicks;

  const StockModel({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.previousPrice,
    required this.changePercent,
    required this.absoluteChange,
    required this.lastUpdated,
    required this.priceHistory,
    required this.isGaining,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.candleHistory,
    required this.simulatedVolume,
    required this.consecutiveTicks,
  });

  TrendBadge get trendBadge {
    if (consecutiveTicks >= 3) return TrendBadge.hot;
    if (consecutiveTicks <= -3) return TrendBadge.falling;
    return TrendBadge.stable;
  }

  String get formattedVolume {
    if (simulatedVolume >= 1000000) {
      return '${(simulatedVolume / 1000000).toStringAsFixed(1)}M';
    }
    if (simulatedVolume >= 1000) {
      return '${(simulatedVolume / 1000).toStringAsFixed(1)}K';
    }
    return simulatedVolume.toStringAsFixed(0);
  }

  factory StockModel.fromPrices({
    required String ticker,
    required String companyName,
    required double currentPrice,
    required double previousPrice,
    required List<double> priceHistory,
    required double open,
    required double high,
    required double low,
    required List<CandleData> candleHistory,
    required double simulatedVolume,
    required int consecutiveTicks,
  }) {
    final change = previousPrice == 0
        ? 0.0
        : ((currentPrice - previousPrice) / previousPrice) * 100;
    return StockModel(
      ticker: ticker,
      companyName: companyName,
      currentPrice: currentPrice,
      previousPrice: previousPrice,
      changePercent: double.parse(change.toStringAsFixed(2)),
      absoluteChange:
          double.parse((currentPrice - previousPrice).toStringAsFixed(2)),
      lastUpdated: DateTime.now(),
      priceHistory: List<double>.unmodifiable(priceHistory),
      isGaining: change >= 0,
      open: open,
      high: high,
      low: low,
      close: currentPrice,
      candleHistory: List<CandleData>.unmodifiable(candleHistory),
      simulatedVolume: simulatedVolume,
      consecutiveTicks: consecutiveTicks,
    );
  }

  @override
  String toString() =>
      'StockModel($ticker, \$${currentPrice.toStringAsFixed(2)}, '
      '${changePercent >= 0 ? "+" : ""}${changePercent.toStringAsFixed(2)}%)';
}
