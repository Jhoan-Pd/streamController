/// app_constants.dart
///
/// Defines all application-wide constants including update intervals,
/// mock stock tickers, UI colors, alert thresholds, and portfolio defaults.
library;

import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // ── Update interval ───────────────────────────────────────────
  static const Duration updateInterval = Duration(seconds: 2);
  static const List<int> speedOptions = [1, 2, 5, 10];

  // ── Price simulation ──────────────────────────────────────────
  static const double maxDeltaPercent = 2.5;
  static const int priceHistoryLength = 10;
  static const int candleHistoryLength = 15;

  // ── Alert threshold ───────────────────────────────────────────
  static const double alertThresholdPercent = 2.0;

  // ── Market simulation ─────────────────────────────────────────
  /// Set to true to always emit price updates regardless of market hours.
  /// In production, set to false to respect market hours.
  static const bool simulateAlways = true;

  // ── Mock tickers & base prices ────────────────────────────────
  static const Map<String, Map<String, dynamic>> mockStocks = {
    'AAPL': {'companyName': 'Apple Inc.', 'basePrice': 182.50},
    'GOOGL': {'companyName': 'Alphabet Inc.', 'basePrice': 141.80},
    'TSLA': {'companyName': 'Tesla Inc.', 'basePrice': 245.30},
    'MSFT': {'companyName': 'Microsoft Corp.', 'basePrice': 415.60},
    'AMZN': {'companyName': 'Amazon.com Inc.', 'basePrice': 185.90},
  };

  // ── Default portfolio holdings ────────────────────────────────
  static const List<Map<String, dynamic>> defaultHoldings = [
    {'ticker': 'AAPL', 'shares': 10, 'avgBuyPrice': 170.00},
    {'ticker': 'TSLA', 'shares': 5, 'avgBuyPrice': 230.00},
    {'ticker': 'MSFT', 'shares': 8, 'avgBuyPrice': 400.00},
  ];

  // ── UI Colors ─────────────────────────────────────────────────
  static const Color gainColor = Color(0xFF4CAF50);
  static const Color lossColor = Color(0xFFF44336);
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color cardBackground = Color(0xFF161B22);
  static const Color surfaceColor = Color(0xFF21262D);
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color accentBlue = Color(0xFF58A6FF);
  static const Color liveIndicator = Color(0xFF3FB950);
  static const Color warningYellow = Color(0xFFD29922);
  static const Color warningOrange = Color(0xFFDB6D28);
}
