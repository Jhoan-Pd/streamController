/// portfolio_screen.dart
///
/// Displays the user's simulated portfolio with real-time P&L.
/// Listens to PortfolioController's portfolioStream via StreamBuilder.
/// Contains ZERO business logic — all computations happen in
/// PortfolioController (Rule 7).
library;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/portfolio_model.dart';
import '../../domain/controllers/portfolio_controller.dart';
import '../widgets/portfolio_summary_widget.dart';

class PortfolioScreen extends StatelessWidget {
  final PortfolioController portfolioController;

  const PortfolioScreen({super.key, required this.portfolioController});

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
            Icon(Icons.account_balance_wallet,
                color: AppConstants.accentBlue, size: 22),
            SizedBox(width: 8),
            Text(
              'My Portfolio',
              style: TextStyle(
                color: AppConstants.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<PortfolioSnapshot>(
        stream: portfolioController.portfolioStream,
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

          final portfolio = snapshot.data!;
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Portfolio summary card
              SliverToBoxAdapter(
                child: PortfolioSummaryWidget(snapshot: portfolio),
              ),
              // Holdings header
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Icon(Icons.list_alt,
                          color: AppConstants.accentBlue, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Holdings',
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
              // Holdings list
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final holding = portfolio.holdings[index];
                    return _HoldingCard(holding: holding);
                  },
                  childCount: portfolio.holdings.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }
}

class _HoldingCard extends StatelessWidget {
  final PortfolioHolding holding;

  const _HoldingCard({required this.holding});

  @override
  Widget build(BuildContext context) {
    final pnlColor =
        holding.isProfit ? AppConstants.gainColor : AppConstants.lossColor;
    final pnlIcon =
        holding.isProfit ? Icons.arrow_upward : Icons.arrow_downward;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pnlColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: pnlColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  holding.ticker,
                  style: TextStyle(
                    color: pnlColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${holding.shares} shares · avg \$${holding.avgBuyPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current',
                      style: TextStyle(
                          color: AppConstants.textSecondary, fontSize: 11)),
                  Text(
                    '\$${holding.currentPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: AppConstants.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('P&L',
                      style: TextStyle(
                          color: AppConstants.textSecondary, fontSize: 11)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(pnlIcon, size: 14, color: pnlColor),
                      const SizedBox(width: 2),
                      Text(
                        '${holding.isProfit ? "+" : ""}'
                        '\$${holding.profitLoss.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: pnlColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
