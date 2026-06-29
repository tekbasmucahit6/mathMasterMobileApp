import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/focus_storage_service.dart';
import '../../services/premium_service.dart';
import '../../widgets/focus_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<FocusStorageService>();
    final premium = context.watch<PremiumService>();
    final settings = storage.settings;

    return FocusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 8),
          Text('Make the app match the way you work.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          _DurationTile(
            title: 'Pomodoro',
            value: settings.pomodoroMinutes,
            min: 5,
            max: 60,
            onChanged: (value) => storage.updateSettings(
              settings.copyWith(pomodoroMinutes: value),
            ),
          ),
          _DurationTile(
            title: 'Short Break',
            value: settings.shortBreakMinutes,
            min: 3,
            max: 20,
            onChanged: (value) => storage.updateSettings(
              settings.copyWith(shortBreakMinutes: value),
            ),
          ),
          _DurationTile(
            title: 'Long Break',
            value: settings.longBreakMinutes,
            min: 10,
            max: 40,
            onChanged: (value) => storage.updateSettings(
              settings.copyWith(longBreakMinutes: value),
            ),
          ),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Goal', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [3, 5, 8, 10].map((goal) {
                    final selected = settings.dailyGoal == goal;
                    return ChoiceChip(
                      selected: selected,
                      label: Text('$goal sessions'),
                      onSelected: (_) => storage.updateSettings(
                        settings.copyWith(dailyGoal: goal),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _ThemeRow(
                  selected: settings.themeMode,
                  onChanged: (mode) => storage.updateSettings(
                    settings.copyWith(themeMode: mode),
                  ),
                ),
                const Divider(height: 28),
                _SettingRow(
                  icon: CupertinoIcons.bell,
                  title: 'Notification Sound',
                  value: settings.notificationSound,
                  onTap: () => storage.updateSettings(
                    settings.copyWith(
                      notificationSound: settings.notificationSound == 'Soft chime'
                          ? 'Gentle bell'
                          : 'Soft chime',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PremiumCard(
            title: premium.isPremium ? 'Premium Active' : 'FocusFlow Premium',
            body: premium.isPremium
                ? 'Unlimited analytics, music, themes, and future features.'
                : 'Monthly, yearly, and lifetime architecture is ready.',
            onTap: () => premium.setDebugPremium(!premium.isPremium),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _SettingRow(
                  icon: CupertinoIcons.arrow_counterclockwise,
                  title: 'Restore Purchases',
                  value: '',
                  onTap: premium.restorePurchases,
                ),
                const Divider(height: 28),
                _SettingRow(
                  icon: CupertinoIcons.lock_shield,
                  title: 'Privacy Policy',
                  value: '',
                  onTap: () => _open('https://example.com/privacy'),
                ),
                const Divider(height: 28),
                _SettingRow(
                  icon: CupertinoIcons.doc_text,
                  title: 'Terms',
                  value: '',
                  onTap: () => _open('https://example.com/terms'),
                ),
                const Divider(height: 28),
                _SettingRow(
                  icon: CupertinoIcons.question_circle,
                  title: 'Support',
                  value: '',
                  onTap: () => _open('mailto:support@example.com'),
                ),
                const Divider(height: 28),
                const _SettingRow(
                  icon: CupertinoIcons.info,
                  title: 'Version',
                  value: '1.0.0',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _open(String value) async {
    final uri = Uri.parse(value);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _DurationTile extends StatelessWidget {
  final String title;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _DurationTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleLarge),
                ),
                Text('$value min', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              onChanged: (next) => onChanged(next.round()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeRow({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(CupertinoIcons.circle_lefthalf_fill),
        const SizedBox(width: 12),
        Expanded(
          child: Text('Theme', style: Theme.of(context).textTheme.bodyLarge),
        ),
        CupertinoSlidingSegmentedControl<ThemeMode>(
          groupValue: selected,
          onValueChanged: (value) {
            if (value != null) onChanged(value);
          },
          children: const {
            ThemeMode.light: Text('Light'),
            ThemeMode.dark: Text('Dark'),
            ThemeMode.system: Text('Auto'),
          },
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
          ),
          if (value.isNotEmpty)
            Text(value, style: Theme.of(context).textTheme.bodyMedium),
          if (onTap != null)
            const Icon(CupertinoIcons.chevron_right, size: 16),
        ],
      ),
    );
  }
}
