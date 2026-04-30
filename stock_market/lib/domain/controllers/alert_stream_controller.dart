/// alert_stream_controller.dart
///
/// Monitors the stock price stream and emits AlertModel events when
/// a stock's change percent breaches the threshold (±2 %).
///
/// This demonstrates STREAM CHAINING — one StreamController feeding
/// another StreamController's input (reactive pipeline pattern).
///
/// BROADCAST: multiple widgets listen (alert banner + notification badge).
library;

import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../data/models/alert_model.dart';
import '../../data/models/stock_model.dart';

/// THREAD NOTE:
/// AlertStreamController subscribes to the stocks broadcast stream.
/// The listener callback runs on the main isolate (same as the emitter).
/// StreamSubscription.cancel() is MANDATORY in dispose() to prevent
/// memory leaks — an uncancelled subscription keeps the object alive
/// even after the widget is removed from the tree (classic leak pattern).

class AlertStreamController {
  final StreamController<AlertModel> _controller =
      StreamController<AlertModel>.broadcast();

  Stream<AlertModel> get alertStream => _controller.stream;

  /// Subscription to the stocks stream — stored as field so we can
  /// cancel it in dispose(). NEVER fire-and-forget a subscription.
  late final StreamSubscription<List<StockModel>> _stockSubscription;

  /// Receives the stocks stream and watches for threshold breaches.
  void initialize(Stream<List<StockModel>> stocksStream) {
    _stockSubscription = stocksStream.listen((stocks) {
      for (final stock in stocks) {
        if (stock.changePercent >= AppConstants.alertThresholdPercent) {
          if (!_controller.isClosed) {
            _controller.add(AlertModel(
              ticker: stock.ticker,
              message:
                  '${stock.ticker} surged +${stock.changePercent.toStringAsFixed(2)}%!',
              type: AlertType.bullish,
              timestamp: DateTime.now(),
              changePercent: stock.changePercent,
            ));
          }
        } else if (stock.changePercent <=
            -AppConstants.alertThresholdPercent) {
          if (!_controller.isClosed) {
            _controller.add(AlertModel(
              ticker: stock.ticker,
              message:
                  '${stock.ticker} dropped ${stock.changePercent.toStringAsFixed(2)}%!',
              type: AlertType.bearish,
              timestamp: DateTime.now(),
              changePercent: stock.changePercent,
            ));
          }
        }
      }
    });
  }

  void dispose() {
    _stockSubscription.cancel(); // cancel subscription FIRST
    _controller.close(); // then close controller
  }
}
