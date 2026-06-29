import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../features/analytics/analytics_screen.dart';
import '../features/focus/focus_screen.dart';
import '../features/music/music_screen.dart';
import '../features/settings/settings_screen.dart';
import '../theme/focus_flow_theme.dart';

class FocusFlowShell extends StatefulWidget {
  const FocusFlowShell({super.key});

  @override
  State<FocusFlowShell> createState() => _FocusFlowShellState();
}

class _FocusFlowShellState extends State<FocusFlowShell> {
  int _index = 0;

  final _screens = const [
    FocusScreen(),
    MusicScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: _screens[_index],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.78),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withOpacity(0.34),
                ),
                boxShadow: FocusFlowShadows.floating,
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    _TabItem(
                      icon: CupertinoIcons.timer,
                      label: 'Focus',
                      selected: _index == 0,
                      onTap: () => setState(() => _index = 0),
                    ),
                    _TabItem(
                      icon: CupertinoIcons.music_note_2,
                      label: 'Music',
                      selected: _index == 1,
                      onTap: () => setState(() => _index = 1),
                    ),
                    _TabItem(
                      icon: CupertinoIcons.chart_bar_alt_fill,
                      label: 'Analytics',
                      selected: _index == 2,
                      onTap: () => setState(() => _index = 2),
                    ),
                    _TabItem(
                      icon: CupertinoIcons.settings,
                      label: 'Settings',
                      selected: _index == 3,
                      onTap: () => setState(() => _index = 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 50,
          decoration: BoxDecoration(
            color: selected ? scheme.onSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 21,
                color: selected ? scheme.surface : scheme.onSurfaceVariant,
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: TextStyle(
                            color: scheme.surface,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
