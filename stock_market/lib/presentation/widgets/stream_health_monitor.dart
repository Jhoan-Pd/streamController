/// stream_health_monitor.dart
///
/// Debug overlay showing stream performance metrics.
/// Toggleable via long-press on AppBar title. Teaches students
/// to think about stream performance. In production, use
/// dart:developer Timeline for profiling.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/controllers/stock_stream_controller.dart';

class StreamHealthMonitor extends StatefulWidget {
  final StockStreamController stockController;

  const StreamHealthMonitor({super.key, required this.stockController});

  @override
  State<StreamHealthMonitor> createState() => _StreamHealthMonitorState();
}

class _StreamHealthMonitorState extends State<StreamHealthMonitor> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Refresh the display every second
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.stockController;
    final lastAge = ctrl.lastEventTime == null
        ? '--'
        : '${DateTime.now().difference(ctrl.lastEventTime!).inMilliseconds}ms ago';
    final avgMs = ctrl.avgInterval == null
        ? '--'
        : '${(ctrl.avgInterval!.inMilliseconds / 1000).toStringAsFixed(2)}s';
    final status = ctrl.isPaused ? '⏸ PAUSED' : '● HEALTHY';
    final statusColor =
        ctrl.isPaused ? AppConstants.warningYellow : AppConstants.gainColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppConstants.accentBlue.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monitor_heart,
                  color: AppConstants.accentBlue, size: 16),
              const SizedBox(width: 8),
              const Text(
                'Stream Health Monitor',
                style: TextStyle(
                  color: AppConstants.accentBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(status,
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          _Row(label: 'Events emitted', value: '${ctrl.totalEventsEmitted}'),
          _Row(label: 'Last tick', value: lastAge),
          _Row(label: 'Avg interval', value: avgMs),
          _Row(label: 'Controllers', value: '3 active'),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppConstants.textSecondary, fontSize: 11)),
          Text(value,
              style: const TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 11,
                  fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
