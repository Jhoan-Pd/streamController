/// alert_model.dart
///
/// Data class for price threshold alerts. AlertStreamController
/// emits these when a stock's change percent breaches the threshold.
library;

enum AlertType { bullish, bearish }

class AlertModel {
  final String ticker;
  final String message;
  final AlertType type;
  final DateTime timestamp;
  final double changePercent;

  const AlertModel({
    required this.ticker,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.changePercent,
  });
}
