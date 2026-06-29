import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/focus_models.dart';
import '../../services/focus_storage_service.dart';
import '../../widgets/focus_scaffold.dart';
import 'focus_controller.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<FocusStorageService>();
    final controller = context.watch<FocusController>();
    final todaySessions = storage.completedPomodorosFor(DateTime.now());
    final goal = storage.settings.dailyGoal;

    return FocusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_greeting(), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text('FocusFlow', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 24),
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Today's Goal", style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text(
                        '$todaySessions / $goal Sessions',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                _GoalRing(progress: (todaySessions / goal).clamp(0, 1)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _ModePicker(controller: controller),
          const SizedBox(height: 26),
          Center(child: _TimerDial(controller: controller)),
          const SizedBox(height: 24),
          _TimerActions(controller: controller),
          const SizedBox(height: 28),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.9,
            children: [
              StatTile(
                icon: CupertinoIcons.clock,
                value: formatDurationCompact(storage.focusSecondsFor(DateTime.now())),
                label: 'Focus Time',
              ),
              StatTile(
                icon: CupertinoIcons.check_mark_circled,
                value: '$todaySessions',
                label: 'Sessions',
              ),
              StatTile(
                icon: CupertinoIcons.flame,
                value: '${storage.currentStreak}',
                label: 'Day Streak',
              ),
            ],
          ),
          if (todaySessions >= goal) ...[
            const SizedBox(height: 18),
            GlassCard(
              child: Row(
                children: [
                  const Icon(CupertinoIcons.sparkles),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Daily goal complete. A quiet win, nicely done.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }
}

class _ModePicker extends StatelessWidget {
  final FocusController controller;

  const _ModePicker({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: FocusMode.values.map((mode) {
          final selected = controller.mode == mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.setMode(mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(21),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    mode.title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: selected
                              ? Theme.of(context).colorScheme.surface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TimerDial extends StatelessWidget {
  final FocusController controller;

  const _TimerDial({required this.controller});

  @override
  Widget build(BuildContext context) {
    final minutes = (controller.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (controller.remainingSeconds % 60).toString().padLeft(2, '0');
    final size = math.min(MediaQuery.of(context).size.width - 64, 310.0);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: controller.progress),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _DialPainter(
              progress: value,
              color: Theme.of(context).colorScheme.onSurface,
              track: Theme.of(context).dividerColor.withOpacity(0.42),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$minutes:$seconds',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 54,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.phase == TimerPhase.running
                        ? 'In flow'
                        : controller.phase == TimerPhase.paused
                            ? 'Paused'
                            : controller.mode.title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;

  const _DialPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.045;
    final rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, trackPaint);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

class _GoalRing extends StatelessWidget {
  final double progress;

  const _GoalRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: CircularProgressIndicator(
        value: progress,
        strokeWidth: 6,
        backgroundColor: Theme.of(context).dividerColor.withOpacity(0.36),
        valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _TimerActions extends StatelessWidget {
  final FocusController controller;

  const _TimerActions({required this.controller});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primaryLabel = controller.isRunning
        ? 'Pause'
        : controller.isPaused
            ? 'Resume'
            : 'Start';
    final primaryIcon = controller.isRunning
        ? CupertinoIcons.pause_fill
        : CupertinoIcons.play_fill;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 58,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.onSurface,
                foregroundColor: scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(29),
                ),
              ),
              onPressed: controller.isRunning ? controller.pause : controller.start,
              icon: Icon(primaryIcon, size: 19),
              label: Text(primaryLabel),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 58,
          width: 58,
          child: IconButton.filledTonal(
            onPressed: controller.reset,
            icon: const Icon(CupertinoIcons.arrow_counterclockwise),
          ),
        ),
      ],
    );
  }
}
