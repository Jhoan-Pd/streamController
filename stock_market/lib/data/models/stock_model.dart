/// stock_model.dart
///
/// Immutable data class representing a single stock at a point in time.
/// Includes computed fields (changePercent, isGaining) so the UI layer
/// never performs business-logic calculations itself (Rule 7).
library;

class StockModel {
  final String ticker;
  final String companyName;
  final double currentPrice;
  final double previousPrice;
  final double changePercent;
  final DateTime lastUpdated;
  final List<double> priceHistory;
  final bool isGaining;

  const StockModel({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.previousPrice,
    required this.changePercent,
    required this.lastUpdated,
    required this.priceHistory,
    required this.isGaining,
  });

  /// Factory that calculates derived fields from raw price data.
  factory StockModel.fromPrices({
    required String ticker,
    required String companyName,
    required double currentPrice,
    required double previousPrice,
    required List<double> priceHistory,
  }) {
    final double change = previousPrice == 0
        ? 0.0
        : ((currentPrice - previousPrice) / previousPrice) * 100;

    return StockModel(
      ticker: ticker,
      companyName: companyName,
      currentPrice: currentPrice,
      previousPrice: previousPrice,
      changePercent: double.parse(change.toStringAsFixed(2)),
      lastUpdated: DateTime.now(),
      priceHistory: List<double>.unmodifiable(priceHistory),
      isGaining: change >= 0,
    );
  }

  /// Creates a copy with an updated price appended to history.
  StockModel copyWithNewPrice(double newPrice) {
    final updatedHistory = List<double>.from(priceHistory)..add(newPrice);
    // Keep only the last N entries (defined in AppConstants).
    if (updatedHistory.length > 10) {
      updatedHistory.removeAt(0);
    }
    return StockModel.fromPrices(
      ticker: ticker,
      companyName: companyName,
      currentPrice: newPrice,
      previousPrice: currentPrice,
      priceHistory: updatedHistory,
    );
  }

  @override
  String toString() =>
      'StockModel($ticker, \$${currentPrice.toStringAsFixed(2)}, '
      '${changePercent >= 0 ? "+" : ""}${changePercent.toStringAsFixed(2)}%)';
}
