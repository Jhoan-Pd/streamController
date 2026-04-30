/// stock_data_service.dart
///
/// Simulates real-time stock prices with OHLC candles, realistic volume,
/// and consecutive tick tracking for trend badges. Pure Dart, no API.
library;

import 'dart:math';

import '../../core/constants/app_constants.dart';
import '../models/candle_data.dart';
import '../models/stock_model.dart';

class StockDataService {
  final Random _random = Random();
  late List<StockModel> _currentStocks;

  /// Consecutive tick direction per ticker: +N = bullish streak, -N = bearish.
  final Map<String, int> _consecutiveTicks = {};

  /// Realistic base volumes per ticker (per simulated interval).
  static const Map<String, double> _baseVolumes = {
    'AAPL': 2300000,
    'GOOGL': 1800000,
    'TSLA': 3300000,
    'MSFT': 2100000,
    'AMZN': 2500000,
  };

  StockDataService() {
    _currentStocks = _initializeStocks();
  }

  List<StockModel> _initializeStocks() {
    return AppConstants.mockStocks.entries.map((entry) {
      final ticker = entry.key;
      final info = entry.value;
      final basePrice = info['basePrice'] as double;
      _consecutiveTicks[ticker] = 0;

      return StockModel.fromPrices(
        ticker: ticker,
        companyName: info['companyName'] as String,
        currentPrice: basePrice,
        previousPrice: basePrice,
        priceHistory: [basePrice],
        open: basePrice,
        high: basePrice,
        low: basePrice,
        candleHistory: [],
        simulatedVolume: _baseVolumes[ticker]!,
        consecutiveTicks: 0,
      );
    }).toList();
  }

  List<StockModel> generateTick() {
    _currentStocks = _currentStocks.map((stock) {
      final newPrice = _applyRandomDelta(stock.currentPrice);
      return _updateStock(stock, newPrice);
    }).toList();
    return List<StockModel>.unmodifiable(_currentStocks);
  }

  List<StockModel> get currentSnapshot =>
      List<StockModel>.unmodifiable(_currentStocks);

  StockModel _updateStock(StockModel stock, double newPrice) {
    // Price history
    final updatedPriceHistory = List<double>.from(stock.priceHistory)
      ..add(newPrice);
    if (updatedPriceHistory.length > AppConstants.priceHistoryLength) {
      updatedPriceHistory.removeAt(0);
    }

    // Consecutive ticks tracking
    if (newPrice > stock.currentPrice) {
      final prev = _consecutiveTicks[stock.ticker]!;
      _consecutiveTicks[stock.ticker] = (prev > 0 ? prev + 1 : 1).clamp(-10, 10);
    } else if (newPrice < stock.currentPrice) {
      final prev = _consecutiveTicks[stock.ticker]!;
      _consecutiveTicks[stock.ticker] = (prev < 0 ? prev - 1 : -1).clamp(-10, 10);
    } else {
      _consecutiveTicks[stock.ticker] = 0;
    }

    // Volume with ±20% random variation
    final baseVol = _baseVolumes[stock.ticker]!;
    final volVariation = (_random.nextDouble() * 0.4) - 0.2;
    final tickVolume = baseVol * (1 + volVariation);

    // OHLC candle
    final candleOpen = stock.currentPrice;
    final candleHigh = [candleOpen, newPrice].reduce(max) +
        _random.nextDouble() * (newPrice * 0.005);
    final candleLow = [candleOpen, newPrice].reduce(min) -
        _random.nextDouble() * (newPrice * 0.005);

    final newCandle = CandleData(
      open: candleOpen,
      high: double.parse(candleHigh.toStringAsFixed(2)),
      low: double.parse(candleLow.toStringAsFixed(2)),
      close: newPrice,
      volume: tickVolume,
      timestamp: DateTime.now(),
    );

    final updatedCandleHistory = List<CandleData>.from(stock.candleHistory)
      ..add(newCandle);
    if (updatedCandleHistory.length > AppConstants.candleHistoryLength) {
      updatedCandleHistory.removeAt(0);
    }

    return StockModel.fromPrices(
      ticker: stock.ticker,
      companyName: stock.companyName,
      currentPrice: newPrice,
      previousPrice: stock.currentPrice,
      priceHistory: updatedPriceHistory,
      open: candleOpen,
      high: double.parse(candleHigh.toStringAsFixed(2)),
      low: double.parse(candleLow.toStringAsFixed(2)),
      candleHistory: updatedCandleHistory,
      simulatedVolume: tickVolume,
      consecutiveTicks: _consecutiveTicks[stock.ticker]!,
    );
  }

  double _applyRandomDelta(double price) {
    final delta =
        (_random.nextDouble() * 2 - 1) * (AppConstants.maxDeltaPercent / 100);
    return double.parse((price * (1 + delta)).toStringAsFixed(2));
  }
}
