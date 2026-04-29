/// stock_stream_controller.dart
///
/// THE HEART of the application.
/// Owns a broadcast StreamController and a Timer.periodic that drives
/// the simulated price feed. Exposes two derived streams:
///   • stocksStream     — the full list of stocks
///   • topGainerStream   — the single stock with the highest % gain
///
/// All business-logic transformations happen here; widgets only display.
library;

import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../data/services/stock_data_service.dart';

/// THREAD MANAGEMENT NOTE:
/// Flutter runs on a single main isolate (UI thread).
/// StreamController operates on this same isolate by default.
///
/// For this project, price simulation is O(n) with n=5 stocks → SAFE.
/// If this were a real WebSocket feed parsing thousands of tickers,
/// we would use:
///   final result = await compute(parseHeavyJson, rawData);
/// or:
///   final isolate = await Isolate.spawn(heavyTask, port.sendPort);
///
/// Rule: if a task takes >16 ms it risks dropping frames → use isolate.
/// Here, generating 5 random doubles is well under 1 ms, so running on
/// the main isolate is perfectly fine and avoids the overhead of
/// serialising data between isolates.

class StockStreamController {
  // ── Dependencies ────────────────────────────────────────────────
  final StockDataService _dataService = StockDataService();

  // ── StreamController (BROADCAST — Rule 1) ──────────────────────
  /// Broadcast because multiple widgets (StockCard, PriceChart,
  /// MarketSummary) listen simultaneously. A single-subscription
  /// stream would throw a "Bad state: Stream has already been
  /// listened to" error in that scenario.
  final StreamController<List<StockModel>> _controller =
      StreamController<List<StockModel>>.broadcast();

  Timer? _timer;

  // ── Public stream getters ──────────────────────────────────────

  /// Stream of all stocks — consumed by the stock card list.
  Stream<List<StockModel>> get stocksStream => _controller.stream;

  /// Derived stream (Rule 8): emits only the top gainer by using
  /// the `.map()` transformer on the broadcast stream.
  Stream<StockModel?> get topGainerStream {
    return _controller.stream.map((stocks) {
      if (stocks.isEmpty) return null;
      return stocks.reduce(
        (a, b) => a.changePercent >= b.changePercent ? a : b,
      );
    });
  }

  // ── Feed control ───────────────────────────────────────────────

  /// Starts the simulated price feed using Timer.periodic (Rule 5).
  /// This method is called from initState(), NEVER from build().
  void startFeed() {
    // Emit the initial snapshot immediately so StreamBuilder's
    // first frame shows data instead of a loading spinner.
    _emitTick();

    _timer = Timer.periodic(AppConstants.updateInterval, (_) {
      _emitTick();
    });
  }

  /// Internal helper that generates a tick and pushes it into the
  /// stream with proper error handling (Rule 4).
  void _emitTick() {
    try {
      final stocks = _dataService.generateTick();

      // Rule 2 — always check isClosed before adding.
      if (!_controller.isClosed) {
        _controller.add(stocks);
      }
    } catch (e, stackTrace) {
      // Rule 4 — surface errors through the stream so the UI can
      // react via snapshot.hasError in StreamBuilder.
      if (!_controller.isClosed) {
        _controller.addError(e, stackTrace);
      }
    }
  }

  // ── Cleanup (Rule 3) ──────────────────────────────────────────

  /// MUST be called from the owning StatefulWidget's dispose().
  /// Order matters: cancel the timer first to stop producing data,
  /// then close the stream to release resources.
  void dispose() {
    _timer?.cancel(); // 1) stop producing
    _controller.close(); // 2) release the stream
  }
}
