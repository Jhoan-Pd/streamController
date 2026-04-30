/// candle_data.dart
///
/// OHLC candle with volume for candlestick chart + volume bars.
library;

class CandleData {
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
  final DateTime timestamp;
  final bool isBullish;

  CandleData({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
    required this.timestamp,
  }) : isBullish = close >= open;
}
