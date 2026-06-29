import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../services/focus_storage_service.dart';
import '../../services/premium_service.dart';
import '../../widgets/focus_scaffold.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<FocusStorageService>();
    final premium = context.watch<PremiumService>();
    final summaries = storage.summaries(days: premium.isPremium ? 14 : 3);

    return FocusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Analytics', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 8),
          Text(
            premium.isPremium
                ? 'Your complete focus history.'
                : 'Free analytics show the last 3 days.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.25,
            children: [
              StatTile(
                icon: CupertinoIcons.clock,
                value: formatDurationCompact(storage.totalFocusSeconds),
                label: 'Total Focus',
              ),
              StatTile(
                icon: CupertinoIcons.check_mark_circled,
                value: '${storage.completedSessions}',
                label: 'Sessions',
              ),
              StatTile(
                icon: CupertinoIcons.arrow_up_right,
                value: formatDurationCompact(storage.longestFocusSeconds),
                label: 'Longest Session',
              ),
              StatTile(
                icon: CupertinoIcons.percent,
                value: '${(storage.completionRate * 100).round()}%',
                label: 'Completion Rate',
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Focus Time', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 18),
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: summaries.reversed.map((summary) {
                      final maxSeconds = math.max(
                        1,
                        summaries.map((item) => item.focusSeconds).fold(0, math.max),
                      );
                      final height = 128 * (summary.focusSeconds / maxSeconds);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 380),
                                curve: Curves.easeOutCubic,
                                height: math.max(8, height.toDouble()),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                DateFormat('E').format(summary.day),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              children: [
                _MetricRow(label: 'Weekly Focus', value: formatDurationCompact(
                  storage
                      .summaries(days: 7)
                      .fold(0, (total, day) => total + day.focusSeconds),
                )),
                _MetricRow(label: 'Monthly Focus', value: formatDurationCompact(
                  storage
                      .summaries(days: 30)
                      .fold(0, (total, day) => total + day.focusSeconds),
                )),
                _MetricRow(
                  label: 'Average Focus',
                  value: formatDurationCompact(storage.averageFocusSeconds.round()),
                ),
                _MetricRow(label: 'Current Streak', value: '${storage.currentStreak} days'),
                _MetricRow(label: 'Best Streak', value: '${storage.bestStreak} days'),
              ],
            ),
          ),
          if (!premium.isPremium) ...[
            const SizedBox(height: 18),
            PremiumCard(
              title: 'Unlock unlimited history',
              body: 'See every trend, streak, and long-term focus pattern.',
              onTap: () => premium.setDebugPremium(true),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
