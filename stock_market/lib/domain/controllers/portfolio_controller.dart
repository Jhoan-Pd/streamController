/// portfolio_controller.dart
///
/// Subscribes to the stock price stream and recalculates the portfolio
/// snapshot on every tick. Emits PortfolioSnapshot through its own
/// broadcast StreamController.
///
/// REACTIVE PIPELINE:
/// StockStreamController (source) → PortfolioController (transformer)
///                                → UI StreamBuilder (sink)
///
/// All computation happens on the main isolate because:
///   - We have max 3 holdings → O(3) loop → <1ms
///   - Safe to run on UI thread with zero frame drop risk
///
/// For a real portfolio with 500+ positions, use:
///   final snapshot = await compute(_computeSnapshotIsolate, holdings);
/// where _computeSnapshotIsolate is a top-level function (required
/// by compute() — closures cannot be passed to Isolate.spawn).
library;

import 'dart:async';

import '../../data/models/portfolio_model.dart';
import '../../data/models/stock_model.dart';
import '../../data/services/portfolio_service.dart';

class PortfolioController {
  /// BROADCAST: PortfolioScreen and PortfolioSummaryWidget both listen.
  final StreamController<PortfolioSnapshot> _controller =
      StreamController<PortfolioSnapshot>.broadcast();

  Stream<PortfolioSnapshot> get portfolioStream => _controller.stream;

  late final StreamSubscription<List<StockModel>> _priceSubscription;

  /// Simulated holdings — user "already owns" these.
  final List<PortfolioHolding> _holdings =
      PortfolioService.createDefaultHoldings();

  /// Subscribes to the stock price stream to update holdings in real-time.
  void initialize(Stream<List<StockModel>> stocksStream) {
    _priceSubscription = stocksStream.listen((stocks) {
      // Update each holding's current price from the live stream
      for (final holding in _holdings) {
        final stock = stocks.where((s) => s.ticker == holding.ticker);
        if (stock.isNotEmpty) {
          holding.currentPrice = stock.first.currentPrice;
        }
      }

      final snapshot = _computeSnapshot();
      if (!_controller.isClosed) {
        _controller.add(snapshot);
      }
    });
  }

  PortfolioSnapshot _computeSnapshot() {
    final totalValue =
        _holdings.fold(0.0, (sum, h) => sum + h.currentValue);
    final totalCost = _holdings.fold(0.0, (sum, h) => sum + h.costBasis);
    final pnl = totalValue - totalCost;
    final pnlPercent = totalCost == 0 ? 0.0 : (pnl / totalCost) * 100;

    return PortfolioSnapshot(
      holdings: List<PortfolioHolding>.unmodifiable(_holdings),
      totalValue: totalValue,
      totalCost: totalCost,
      totalProfitLoss: pnl,
      totalProfitLossPercent: double.parse(pnlPercent.toStringAsFixed(2)),
      timestamp: DateTime.now(),
    );
  }

  void dispose() {
    _priceSubscription.cancel();
    _controller.close();
  }
}
