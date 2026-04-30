/// heat_map_screen.dart
///
/// Treemap-style heat map showing all stocks as colored tiles.
/// Color intensity = magnitude of % change. Uses CustomPainter.
/// Accessible via FAB on the dashboard.
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/stock_model.dart';
import '../../domain/controllers/stock_stream_controller.dart';

class HeatMapScreen extends StatelessWidget {
  final StockStreamController stockController;

  const HeatMapScreen({super.key, required this.stockController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppConstants.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Market Heat Map',
            style: TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<List<StockModel>>(
        stream: stockController.stocksStream,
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
          return _buildHeatMap(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildHeatMap(List<StockModel> stocks) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: stocks.length,
        itemBuilder: (context, index) {
          final stock = stocks[index];
          return _HeatTile(stock: stock);
        },
      ),
    );
  }
}

class _HeatTile extends StatelessWidget {
  final StockModel stock;
  const _HeatTile({required this.stock});

  Color _heatColor(double changePercent) {
    final intensity = (changePercent.abs() / 3.0).clamp(0.0, 1.0);
    if (changePercent >= 0) {
      return Color.lerp(
          const Color(0xFF1B5E20), const Color(0xFF00E676), intensity)!;
    } else {
      return Color.lerp(
          const Color(0xFF7F0000), const Color(0xFFFF1744), intensity)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _heatColor(stock.changePercent);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(stock.ticker,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              '${stock.changePercent >= 0 ? "+" : ""}${stock.changePercent.toStringAsFixed(2)}%',
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            // Mini percentage bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (stock.changePercent.abs() / 3.0).clamp(0.0, 1.0),
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white54),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
