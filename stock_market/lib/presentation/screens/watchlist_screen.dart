/// watchlist_screen.dart
///
/// Displays stocks the user has added to their watchlist.
/// Uses the watchlistStocksStream derived stream from
/// StockStreamController — a .map() transformation that filters
/// the full stock list to only watchlisted tickers.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/stock_stream_controller.dart';
import '../screens/detail_screen.dart';
import '../widgets/watchlist_card_widget.dart';

class WatchlistScreen extends StatelessWidget {
  final StockStreamController stockController;

  const WatchlistScreen({super.key, required this.stockController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        centerTitle: false,
        title: const Row(
          children: [
            Icon(Icons.star, color: AppConstants.warningYellow, size: 22),
            SizedBox(width: 8),
            Text(
              'Watchlist',
              style: TextStyle(
                color: AppConstants.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<StockModel>>(
        stream: stockController.watchlistStocksStream,
        builder: (context, snapshot) {
          // Rule 6 — all 3 states
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}',
                  style: const TextStyle(color: AppConstants.lossColor)),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                  color: AppConstants.accentBlue),
            );
          }

          final stocks = snapshot.data!;

          if (stocks.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_border,
                      size: 64,
                      color: AppConstants.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  const Text(
                    'Your watchlist is empty',
                    style: TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap on a stock card to add it',
                    style: TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final stock = stocks[index];
              return WatchlistCardWidget(
                stock: stock,
                onRemove: () {
                  stockController.removeFromWatchlist(stock.ticker);
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(
                        ticker: stock.ticker,
                        stockController: stockController,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
