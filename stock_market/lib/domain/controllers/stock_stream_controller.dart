/// stock_stream_controller.dart
///
/// THE HEART — broadcast StreamController with Timer.periodic feed.
/// Exposes derived streams: topGainer, watchlist, filtered (search+sort).
/// Implements pause/resume, speed control, market status, sort, search,
/// and stream health tracking.
library;

import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../data/models/watchlist_model.dart';
import '../../data/services/stock_data_service.dart';

/// THREAD MANAGEMENT NOTE:
/// Price simulation is O(n) with n=5 stocks — well under 1 ms.
/// Safe on the main isolate. For thousands of tickers, use compute().

enum MarketStatus { preMarket, open, afterHours, closed }
enum SortMode { byChange, byPrice, byName }

class StockStreamController {
  final StockDataService _dataService = StockDataService();

  /// BROADCAST — multiple widgets listen simultaneously.
  final StreamController<List<StockModel>> _controller =
      StreamController<List<StockModel>>.broadcast();
  final StreamController<WatchlistModel> _watchlistController =
      StreamController<WatchlistModel>.broadcast();
  final StreamController<MarketStatus> _marketStatusController =
      StreamController<MarketStatus>.broadcast();

  Timer? _timer;
  Timer? _marketStatusTimer;
  bool _isPaused = false;
  Duration _updateInterval = AppConstants.updateInterval;
  WatchlistModel _watchlist = const WatchlistModel(tickers: {});
  SortMode _sortMode = SortMode.byChange;
  String _currentQuery = '';
  List<StockModel> _lastStocks = [];

  // ── Stream health tracking ─────────────────────────────────────
  int _totalEventsEmitted = 0;
  DateTime? _lastEventTime;
  final List<Duration> _intervals = [];

  int get totalEventsEmitted => _totalEventsEmitted;
  DateTime? get lastEventTime => _lastEventTime;
  Duration? get avgInterval => _intervals.isEmpty
      ? null
      : Duration(
          milliseconds: _intervals.map((d) => d.inMilliseconds).reduce((a, b) => a + b) ~/
              _intervals.length);

  // ── Public stream getters ──────────────────────────────────────
  Stream<List<StockModel>> get stocksStream => _controller.stream;

  Stream<StockModel?> get topGainerStream => _controller.stream.map((stocks) {
        if (stocks.isEmpty) return null;
        return stocks.reduce(
            (a, b) => a.changePercent >= b.changePercent ? a : b);
      });

  /// STREAM NOTE: Search uses .map() transformer on broadcast stream.
  /// No debounce needed — filtering O(5) is instantaneous.
  /// For real API search, add debounce via Stream.periodic + switchMap.
  Stream<List<StockModel>> get filteredStocksStream =>
      _controller.stream.map((stocks) {
        var filtered = stocks;
        if (_currentQuery.isNotEmpty) {
          filtered = filtered
              .where((s) =>
                  s.ticker.toLowerCase().contains(_currentQuery) ||
                  s.companyName.toLowerCase().contains(_currentQuery))
              .toList();
        }
        return _sortStocks(filtered);
      });

  Stream<List<StockModel>> get watchlistStocksStream =>
      _controller.stream.map((stocks) =>
          stocks.where((s) => _watchlist.tickers.contains(s.ticker)).toList());

  Stream<WatchlistModel> get watchlistStream => _watchlistController.stream;
  Stream<MarketStatus> get marketStatusStream =>
      _marketStatusController.stream;

  bool get isPaused => _isPaused;
  Duration get updateInterval => _updateInterval;
  SortMode get sortMode => _sortMode;

  // ── Feed control ───────────────────────────────────────────────
  void startFeed() {
    _emitTick();
    _emitMarketStatus();
    _timer?.cancel();
    _timer = Timer.periodic(_updateInterval, (_) => _emitTick());
    _marketStatusTimer?.cancel();
    _marketStatusTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _emitMarketStatus());
  }

  void pauseFeed() {
    _isPaused = true;
    _timer?.cancel();
    _timer = null;
  }

  void resumeFeed() {
    if (_isPaused) {
      _isPaused = false;
      startFeed();
    }
  }

  void changeUpdateInterval(int seconds) {
    _updateInterval = Duration(seconds: seconds);
    if (!_isPaused) {
      _timer?.cancel();
      _timer = Timer.periodic(_updateInterval, (_) => _emitTick());
    }
  }

  // ── Sort ───────────────────────────────────────────────────────
  void setSortMode(SortMode mode) {
    _sortMode = mode;
    if (_lastStocks.isNotEmpty && !_controller.isClosed) {
      _controller.add(_lastStocks);
    }
  }

  List<StockModel> _sortStocks(List<StockModel> stocks) {
    final sorted = List<StockModel>.from(stocks);
    switch (_sortMode) {
      case SortMode.byChange:
        sorted.sort((a, b) => b.changePercent.compareTo(a.changePercent));
      case SortMode.byPrice:
        sorted.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
      case SortMode.byName:
        sorted.sort((a, b) => a.ticker.compareTo(b.ticker));
    }
    return sorted;
  }

  // ── Search ─────────────────────────────────────────────────────
  void onSearchChanged(String query) {
    _currentQuery = query.toLowerCase().trim();
    if (_lastStocks.isNotEmpty && !_controller.isClosed) {
      _controller.add(_lastStocks);
    }
  }

  // ── Watchlist ──────────────────────────────────────────────────
  void addToWatchlist(String ticker) {
    _watchlist = _watchlist.addTicker(ticker);
    if (!_watchlistController.isClosed) _watchlistController.add(_watchlist);
  }

  void removeFromWatchlist(String ticker) {
    _watchlist = _watchlist.removeTicker(ticker);
    if (!_watchlistController.isClosed) _watchlistController.add(_watchlist);
  }

  bool isInWatchlist(String ticker) => _watchlist.contains(ticker);

  // ── Internal ───────────────────────────────────────────────────
  void _emitTick() {
    try {
      final status = _getMarketStatus();
      if (status == MarketStatus.closed && !AppConstants.simulateAlways) return;

      final stocks = _dataService.generateTick();
      _lastStocks = stocks;

      // Health tracking
      _totalEventsEmitted++;
      final now = DateTime.now();
      if (_lastEventTime != null) {
        _intervals.add(now.difference(_lastEventTime!));
        if (_intervals.length > 50) _intervals.removeAt(0);
      }
      _lastEventTime = now;

      if (!_controller.isClosed) _controller.add(stocks);
    } catch (e, st) {
      if (!_controller.isClosed) _controller.addError(e, st);
    }
  }

  void _emitMarketStatus() {
    if (!_marketStatusController.isClosed) {
      _marketStatusController.add(_getMarketStatus());
    }
  }

  MarketStatus _getMarketStatus() {
    final hour = DateTime.now().hour;
    if (hour >= 9 && hour < 16) return MarketStatus.open;
    if (hour >= 7 && hour < 9) return MarketStatus.preMarket;
    if (hour >= 16 && hour < 20) return MarketStatus.afterHours;
    return MarketStatus.closed;
  }

  void dispose() {
    _timer?.cancel();
    _marketStatusTimer?.cancel();
    _controller.close();
    _watchlistController.close();
    _marketStatusController.close();
  }
}
