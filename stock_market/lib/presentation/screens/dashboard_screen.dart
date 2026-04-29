/// dashboard_screen.dart
///
/// The main screen of the application. As a StatefulWidget it owns the
/// StockStreamController lifecycle:
///   • initState()  → creates the controller and starts the feed
///   • dispose()    → cancels the timer and closes the stream
///
/// Uses StreamBuilder to reactively rebuild whenever the stream emits
/// new stock data. Handles all three snapshot states (Rule 6):
///   1. hasData  → render the stock list
///   2. hasError → render an error message
///   3. waiting  → render a loading indicator
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/stock_stream_controller.dart';
import '../widgets/market_summary_widget.dart';
import '../widgets/stock_card_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final StockStreamController _stockController;

  // ── Lifecycle (Rule 7 — Section 7) ─────────────────────────────

  @override
  void initState() {
    super.initState();
    _stockController = StockStreamController();
    _stockController.startFeed(); // begin Timer.periodic
  }

  @override
  void dispose() {
    _stockController.dispose(); // cancel timer + close stream
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: _buildAppBar(),
      body: StreamBuilder<List<StockModel>>(
        stream: _stockController.stocksStream,
        builder: (context, snapshot) {
          // Rule 6 — handle all 3 states.

          // State 2: error
          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }

          // State 3: waiting (no data yet)
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppConstants.accentBlue,
              ),
            );
          }

          // State 1: hasData → render the dashboard
          final stocks = snapshot.data!;
          return _buildDashboard(stocks);
        },
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppConstants.darkBackground,
      elevation: 0,
      centerTitle: false,
      title: Row(
        children: [
          // Glowing LIVE indicator
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppConstants.liveIndicator,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppConstants.liveIndicator.withValues(alpha: 0.6),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Stock Market Live',
            style: TextStyle(
              color: AppConstants.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ],
      ),
      actions: [
        // Live timestamp
        StreamBuilder<List<StockModel>>(
          stream: _stockController.stocksStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            final time = snapshot.data!.first.lastUpdated;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_pad(time.hour)}:${_pad(time.minute)}:${_pad(time.second)}',
                  style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ── Dashboard body ─────────────────────────────────────────────

  Widget _buildDashboard(List<StockModel> stocks) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Market Summary (uses its own StreamBuilder on topGainerStream)
        SliverToBoxAdapter(
          child: MarketSummaryWidget(
            topGainerStream: _stockController.topGainerStream,
            stocksStream: _stockController.stocksStream,
          ),
        ),

        // Section header
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.candlestick_chart,
                    color: AppConstants.accentBlue, size: 18),
                SizedBox(width: 8),
                Text(
                  'Stocks',
                  style: TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Stock cards
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return StockCardWidget(stock: stocks[index]);
            },
            childCount: stocks.length,
          ),
        ),

        // Bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  // ── Error state ────────────────────────────────────────────────

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                color: AppConstants.lossColor, size: 48),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: const TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: AppConstants.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────

  String _pad(int n) => n.toString().padLeft(2, '0');
}
