/// portfolio_service.dart
///
/// Provides the default simulated portfolio holdings.
/// In production this would load from a database or API.
library;

import '../../core/constants/app_constants.dart';
import '../models/portfolio_model.dart';

class PortfolioService {
  PortfolioService._();

  /// Creates the default set of holdings from AppConstants.
  static List<PortfolioHolding> createDefaultHoldings() {
    return AppConstants.defaultHoldings.map((data) {
      final stockInfo = AppConstants.mockStocks[data['ticker']]!;
      return PortfolioHolding(
        ticker: data['ticker'] as String,
        companyName: stockInfo['companyName'] as String,
        shares: data['shares'] as int,
        avgBuyPrice: data['avgBuyPrice'] as double,
        currentPrice: stockInfo['basePrice'] as double,
      );
    }).toList();
  }
}
