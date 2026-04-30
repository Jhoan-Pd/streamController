/// trend_badge_widget.dart
///
/// Shows 🔥 Hot or ⚠️ Falling badge based on consecutive tick streaks.
/// Stable trend shows nothing (SizedBox.shrink).
library;

import 'package:flutter/material.dart';

import '../../data/models/stock_model.dart';

class TrendBadgeWidget extends StatelessWidget {
  final TrendBadge badge;

  const TrendBadgeWidget({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    if (badge == TrendBadge.stable) return const SizedBox.shrink();

    final isHot = badge == TrendBadge.hot;
    final bgColor = isHot
        ? const Color(0xFFE65100).withValues(alpha: 0.2)
        : const Color(0xFFB71C1C).withValues(alpha: 0.2);
    final textColor =
        isHot ? const Color(0xFFFF9800) : const Color(0xFFF44336);
    final label = isHot ? '🔥 Hot' : '⚠️ Falling';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
