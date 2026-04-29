/// app_constants.dart
///
/// Defines all application-wide constants including update intervals,
/// mock stock tickers with realistic base prices, and UI color codes.
/// Centralising these values makes them easy to tune without touching
/// business logic or UI code.
library;

import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._(); // prevent instantiation

  // ── Update interval ───────────────────────────────────────────────
  /// How often the simulated price feed emits new data.
  static const Duration updateInterval = Duration(seconds: 2);

  // ── Price simulation ──────────────────────────────────────────────
  /// Maximum random price swing per tick (±2.5 %).
  static const double maxDeltaPercent = 2.5;

  /// Number of historical prices kept per stock for the mini chart.
  static const int priceHistoryLength = 10;

  // ── Mock tickers & base prices ────────────────────────────────────
  static const Map<String, Map<String, dynamic>> mockStocks = {
    'AAPL': {'companyName': 'Apple Inc.', 'basePrice': 182.50},
    'GOOGL': {'companyName': 'Alphabet Inc.', 'basePrice': 141.80},
    'TSLA': {'companyName': 'Tesla Inc.', 'basePrice': 245.30},
    'MSFT': {'companyName': 'Microsoft Corp.', 'basePrice': 415.60},
    'AMZN': {'companyName': 'Amazon.com Inc.', 'basePrice': 185.90},
  };

  // ── UI Colors ─────────────────────────────────────────────────────
  static const Color gainColor = Color(0xFF4CAF50);
  static const Color lossColor = Color(0xFFF44336);
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color cardBackground = Color(0xFF161B22);
  static const Color surfaceColor = Color(0xFF21262D);
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color accentBlue = Color(0xFF58A6FF);
  static const Color liveIndicator = Color(0xFF3FB950);
}
