/// portfolio_model.dart
///
/// Models for the portfolio tracker feature.
/// PortfolioHolding has a mutable currentPrice field that gets updated
/// each tick by PortfolioController. In production, prefer immutable
/// copyWith patterns — mutable fields are used here to match the
/// educational specification.
library;

class PortfolioHolding {
  final String ticker;
  final String companyName;
  final int shares;
  final double avgBuyPrice;
  double currentPrice;

  PortfolioHolding({
    required this.ticker,
    required this.companyName,
    required this.shares,
    required this.avgBuyPrice,
    this.currentPrice = 0.0,
  });

  double get currentValue => shares * currentPrice;
  double get costBasis => shares * avgBuyPrice;
  double get profitLoss => currentValue - costBasis;
  double get profitLossPercent =>
      avgBuyPrice == 0 ? 0 : (profitLoss / costBasis) * 100;
  bool get isProfit => profitLoss >= 0;
}

class PortfolioSnapshot {
  final List<PortfolioHolding> holdings;
  final double totalValue;
  final double totalCost;
  final double totalProfitLoss;
  final double totalProfitLossPercent;
  final DateTime timestamp;

  const PortfolioSnapshot({
    required this.holdings,
    required this.totalValue,
    required this.totalCost,
    required this.totalProfitLoss,
    required this.totalProfitLossPercent,
    required this.timestamp,
  });

  bool get isProfit => totalProfitLoss >= 0;
}
