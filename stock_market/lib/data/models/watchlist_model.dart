/// watchlist_model.dart
///
/// Immutable model representing the user's stock watchlist.
/// Uses copy-on-write pattern: addTicker/removeTicker return
/// new instances rather than mutating internal state.
library;

class WatchlistModel {
  final Set<String> tickers;

  const WatchlistModel({required this.tickers});

  WatchlistModel addTicker(String t) =>
      WatchlistModel(tickers: {...tickers, t});

  WatchlistModel removeTicker(String t) =>
      WatchlistModel(tickers: Set<String>.from(tickers)..remove(t));

  bool contains(String t) => tickers.contains(t);

  int get count => tickers.length;
}
