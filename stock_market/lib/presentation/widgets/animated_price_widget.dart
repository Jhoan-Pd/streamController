/// animated_price_widget.dart
///
/// Odometer-style price counter using AnimatedSwitcher with slide+fade.
/// Digits roll from top when the price changes. No external packages.
library;

import 'package:flutter/material.dart';

class AnimatedPriceWidget extends StatelessWidget {
  final double price;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;

  const AnimatedPriceWidget({
    super.key,
    required this.price,
    this.color = Colors.white,
    this.fontSize = 22,
    this.fontWeight = FontWeight.bold,
  });

  @override
  Widget build(BuildContext context) {
    final priceString = '\$${price.toStringAsFixed(2)}';
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.5),
            end: Offset.zero,
          ).animate(CurvedAnimation(
              parent: animation, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Text(
        priceString,
        key: ValueKey(priceString), // critical for AnimatedSwitcher
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        ),
      ),
    );
  }
}
