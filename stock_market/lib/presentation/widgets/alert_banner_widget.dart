/// alert_banner_widget.dart
///
/// Displays a dismissible colored banner at the top of the dashboard
/// when an alert fires. Auto-hides after 3 seconds.
/// Uses AnimatedSlide to slide in from the top.
///
/// Listens to alertStream — contains ZERO business logic.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/alert_model.dart';

class AlertBannerWidget extends StatefulWidget {
  final Stream<AlertModel> alertStream;

  const AlertBannerWidget({super.key, required this.alertStream});

  @override
  State<AlertBannerWidget> createState() => _AlertBannerWidgetState();
}

class _AlertBannerWidgetState extends State<AlertBannerWidget> {
  AlertModel? _currentAlert;
  bool _visible = false;
  Timer? _hideTimer;
  StreamSubscription<AlertModel>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.alertStream.listen((alert) {
      _hideTimer?.cancel();
      setState(() {
        _currentAlert = alert;
        _visible = true;
      });
      _hideTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _visible = false);
        }
      });
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentAlert == null) return const SizedBox.shrink();

    final alert = _currentAlert!;
    final isBullish = alert.type == AlertType.bullish;
    final color = isBullish ? AppConstants.gainColor : AppConstants.lossColor;
    final icon = isBullish ? Icons.trending_up : Icons.trending_down;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      offset: _visible ? Offset.zero : const Offset(0, -1.5),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _visible ? 1.0 : 0.0,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  alert.message,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _visible = false),
                child: Icon(Icons.close, color: color, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
