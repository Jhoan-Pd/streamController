/// stock_data_service.dart
///
/// Simulates a real-time stock price feed WITHOUT any external API.
/// On each tick it applies a random delta (±2.5 %) to every stock and
/// maintains a rolling price history list for mini-chart rendering.
///
/// This class is pure Dart — it knows nothing about Flutter widgets.
library;

import 'dart:math';

import '../../core/constants/app_constants.dart';
import '../models/stock_model.dart';

class StockDataService {
  final Random _random = Random();

  /// Internal mutable state: current snapshot of all stocks.
  late List<StockModel> _currentStocks;

  StockDataService() {
    _currentStocks = _initializeStocks();
  }

  // ── Initialization ──────────────────────────────────────────────
  List<StockModel> _initializeStocks() {
    return AppConstants.mockStocks.entries.map((entry) {
      final ticker = entry.key;
      final info = entry.value;
      final basePrice = (info['basePrice'] as double);

      return StockModel.fromPrices(
        ticker: ticker,
        companyName: info['companyName'] as String,
        currentPrice: basePrice,
        previousPrice: basePrice,
        priceHistory: [basePrice],
      );
    }).toList();
  }

  // ── Public API ──────────────────────────────────────────────────
  /// Generates the next price tick for every stock.
  /// Returns a NEW list (immutable semantics for the stream).
  List<StockModel> generateTick() {
    _currentStocks = _currentStocks.map((stock) {
      final newPrice = _applyRandomDelta(stock.currentPrice);
      return stock.copyWithNewPrice(newPrice);
    }).toList();

    return List<StockModel>.unmodifiable(_currentStocks);
  }

  /// Returns the latest snapshot without generating new prices.
  List<StockModel> get currentSnapshot =>
      List<StockModel>.unmodifiable(_currentStocks);

  // ── Private helpers ─────────────────────────────────────────────
  double _applyRandomDelta(double price) {
    // Random delta between -maxDelta% and +maxDelta%
    final delta = (_random.nextDouble() * 2 - 1) *
        (AppConstants.maxDeltaPercent / 100);
    final newPrice = price * (1 + delta);
    // Round to 2 decimals to mimic real market precision.
    return double.parse(newPrice.toStringAsFixed(2));
  }
}
