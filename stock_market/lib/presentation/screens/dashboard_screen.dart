/// dashboard_screen.dart
///
/// Main Market tab with search bar, sort buttons, speed selector,
/// alert banner, market status, pause/resume, stream health monitor
/// (toggle via long-press on title), and heat map FAB.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/alert_stream_controller.dart';
import '../../domain/controllers/stock_stream_controller.dart';
import '../widgets/alert_banner_widget.dart';
import '../widgets/market_summary_widget.dart';
import '../widgets/stock_card_widget.dart';
import '../widgets/stream_health_monitor.dart';
import 'heat_map_screen.dart';

class DashboardScreen extends StatefulWidget {
  final StockStreamController stockController;
  final AlertStreamController alertController;

  const DashboardScreen({
    super.key,
    required this.stockController,
    required this.alertController,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _selectedSpeed;
  bool _showHealthMonitor = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedSpeed = widget.stockController.updateInterval.inSeconds;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: _buildAppBar(),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                HeatMapScreen(stockController: widget.stockController),
          ),
        ),
        backgroundColor: AppConstants.accentBlue,
        child: const Icon(Icons.grid_view, color: Colors.white, size: 20),
      ),
      body: StreamBuilder<List<StockModel>>(
        stream: widget.stockController.filteredStocksStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _buildError(snapshot.error.toString());
          if (!snapshot.hasData) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppConstants.accentBlue));
          }
          return _buildDashboard(snapshot.data!);
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppConstants.darkBackground,
      elevation: 0,
      centerTitle: false,
      title: GestureDetector(
        onLongPress: () =>
            setState(() => _showHealthMonitor = !_showHealthMonitor),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: widget.stockController.isPaused
                    ? AppConstants.textSecondary
                    : AppConstants.liveIndicator,
                shape: BoxShape.circle,
                boxShadow: widget.stockController.isPaused
                    ? []
                    : [
                        BoxShadow(
                          color: AppConstants.liveIndicator
                              .withValues(alpha: 0.6),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              widget.stockController.isPaused ? 'PAUSED' : 'Stock Market Live',
              style: TextStyle(
                color: widget.stockController.isPaused
                    ? AppConstants.textSecondary
                    : AppConstants.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      actions: [
        StreamBuilder<MarketStatus>(
          stream: widget.stockController.marketStatusStream,
          builder: (context, snap) =>
              _buildStatusBadge(snap.data ?? MarketStatus.open),
        ),
        IconButton(
          onPressed: () => setState(() {
            if (widget.stockController.isPaused) {
              widget.stockController.resumeFeed();
            } else {
              widget.stockController.pauseFeed();
            }
          }),
          icon: Icon(
            widget.stockController.isPaused ? Icons.play_arrow : Icons.pause,
            color: AppConstants.textPrimary,
          ),
        ),
        StreamBuilder<List<StockModel>>(
          stream: widget.stockController.stocksStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            final t = snapshot.data!.first.lastUpdated;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_pad(t.hour)}:${_pad(t.minute)}:${_pad(t.second)}',
                  style: const TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 13,
                      fontFamily: 'monospace'),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusBadge(MarketStatus status) {
    final (String label, Color color) = switch (status) {
      MarketStatus.open => ('OPEN', AppConstants.gainColor),
      MarketStatus.preMarket => ('PRE', AppConstants.warningYellow),
      MarketStatus.afterHours => ('AH', AppConstants.warningOrange),
      MarketStatus.closed => ('CLOSED', AppConstants.textSecondary),
    };
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildDashboard(List<StockModel> stocks) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: AlertBannerWidget(
              alertStream: widget.alertController.alertStream),
        ),
        // Stream health monitor (toggle)
        if (_showHealthMonitor)
          SliverToBoxAdapter(
            child:
                StreamHealthMonitor(stockController: widget.stockController),
          ),
        SliverToBoxAdapter(
          child: MarketSummaryWidget(
            stocksStream: widget.stockController.stocksStream,
            topGainerStream: widget.stockController.topGainerStream,
          ),
        ),
        // Search bar
        SliverToBoxAdapter(child: _buildSearchBar()),
        // Speed + Sort row
        SliverToBoxAdapter(child: _buildControlsRow()),
        // Section header
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Icon(Icons.candlestick_chart,
                    color: AppConstants.accentBlue, size: 18),
                SizedBox(width: 8),
                Text('Stocks',
                    style: TextStyle(
                        color: AppConstants.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        // Stock cards
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => StockCardWidget(
              key: ValueKey(stocks[index].ticker),
              stock: stocks[index],
              stockController: widget.stockController,
            ),
            childCount: stocks.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: _searchCtrl,
        onChanged: widget.stockController.onSearchChanged,
        style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search stocks...',
          hintStyle: const TextStyle(color: AppConstants.textSecondary),
          prefixIcon:
              const Icon(Icons.search, color: AppConstants.textSecondary, size: 20),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear,
                      color: AppConstants.textSecondary, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    widget.stockController.onSearchChanged('');
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: AppConstants.cardBackground,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildControlsRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Speed buttons
          const Icon(Icons.speed, color: AppConstants.textSecondary, size: 16),
          const SizedBox(width: 6),
          ...AppConstants.speedOptions.map((s) => _chip(
                '${s}s',
                _selectedSpeed == s,
                () => setState(() {
                  _selectedSpeed = s;
                  widget.stockController.changeUpdateInterval(s);
                }),
              )),
          const SizedBox(width: 8),
          Container(width: 1, height: 20, color: AppConstants.surfaceColor),
          const SizedBox(width: 8),
          // Sort buttons
          const Icon(Icons.sort, color: AppConstants.textSecondary, size: 16),
          const SizedBox(width: 6),
          _chip('%', widget.stockController.sortMode == SortMode.byChange,
              () => _setSort(SortMode.byChange)),
          _chip('\$', widget.stockController.sortMode == SortMode.byPrice,
              () => _setSort(SortMode.byPrice)),
          _chip('AZ', widget.stockController.sortMode == SortMode.byName,
              () => _setSort(SortMode.byName)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? AppConstants.accentBlue.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppConstants.accentBlue
                  : AppConstants.textSecondary.withValues(alpha: 0.3),
            ),
          ),
          child: Text(label,
              style: TextStyle(
                color: selected
                    ? AppConstants.accentBlue
                    : AppConstants.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              )),
        ),
      ),
    );
  }

  void _setSort(SortMode mode) {
    setState(() => widget.stockController.setSortMode(mode));
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline,
              color: AppConstants.lossColor, size: 48),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(color: AppConstants.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
