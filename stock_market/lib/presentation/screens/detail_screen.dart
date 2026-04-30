/// detail_screen.dart
///
/// Detailed stock view with large price, full candlestick chart (with
/// volume bars and tooltip), OHLC stats, and watchlist toggle.
///
/// Reuses the SAME StockStreamController via constructor injection.
/// NEVER create a new controller here — that would start a second timer.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/stock_stream_controller.dart';
import '../widgets/animated_price_widget.dart';
import '../widgets/candlestick_chart_widget.dart';

class DetailScreen extends StatefulWidget {
  final String ticker;
  final StockStreamController stockController;

  const DetailScreen({
    super.key,
    required this.ticker,
    required this.stockController,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Stream<StockModel> get _singleStockStream =>
      widget.stockController.stocksStream.map(
          (stocks) => stocks.firstWhere((s) => s.ticker == widget.ticker));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: AppConstants.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: StreamBuilder<StockModel>(
          stream: _singleStockStream,
          builder: (context, snap) {
            final name = snap.hasData ? snap.data!.companyName : '';
            return Text('${widget.ticker} — $name',
                style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600));
          },
        ),
      ),
      body: StreamBuilder<StockModel>(
        stream: _singleStockStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: const TextStyle(color: AppConstants.lossColor)));
          }
          if (!snapshot.hasData) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppConstants.accentBlue));
          }
          return _buildContent(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildContent(StockModel stock) {
    final color =
        stock.isGaining ? AppConstants.gainColor : AppConstants.lossColor;
    final arrow =
        stock.isGaining ? Icons.arrow_upward : Icons.arrow_downward;
    final inWatchlist = widget.stockController.isInWatchlist(stock.ticker);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Large price
          Center(
            child: Column(
              children: [
                AnimatedPriceWidget(
                  price: stock.currentPrice,
                  color: AppConstants.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(arrow, size: 18, color: color),
                    const SizedBox(width: 4),
                    Text(
                      '${stock.isGaining ? "+" : ""}${stock.absoluteChange.toStringAsFixed(2)}',
                      style: TextStyle(
                          color: color,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${stock.changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                          color: color.withValues(alpha: 0.8), fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Candlestick chart
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppConstants.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Price Chart',
                    style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                CandlestickChartWidget(
                    candles: stock.candleHistory, height: 300),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stats row
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _Stat(label: 'Open', value: '\$${stock.open.toStringAsFixed(2)}'),
                _Stat(label: 'High', value: '\$${stock.high.toStringAsFixed(2)}'),
                _Stat(label: 'Low', value: '\$${stock.low.toStringAsFixed(2)}'),
                _Stat(label: 'Volume', value: stock.formattedVolume),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Watchlist button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() {
                if (inWatchlist) {
                  widget.stockController.removeFromWatchlist(stock.ticker);
                } else {
                  widget.stockController.addToWatchlist(stock.ticker);
                }
              }),
              icon: Icon(
                inWatchlist ? Icons.star : Icons.star_border,
                color: inWatchlist
                    ? AppConstants.warningYellow
                    : AppConstants.textSecondary,
              ),
              label: Text(
                inWatchlist ? 'Remove from Watchlist' : 'Add to Watchlist',
                style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.surfaceColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: (inWatchlist
                            ? AppConstants.warningYellow
                            : AppConstants.textSecondary)
                        .withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppConstants.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
