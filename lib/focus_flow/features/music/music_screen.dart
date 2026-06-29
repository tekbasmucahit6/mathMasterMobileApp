import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/focus_models.dart';
import '../../services/music_service.dart';
import '../../services/premium_service.dart';
import '../../widgets/focus_scaffold.dart';

class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicService>();
    final premium = context.watch<PremiumService>();

    return FocusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Music', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 8),
          Text(
            'Ambient soundscapes for deeper sessions.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Row(
              children: [
                Icon(
                  music.playingTitle == null
                      ? CupertinoIcons.speaker_slash
                      : CupertinoIcons.speaker_2,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    music.playingTitle == null
                        ? 'Nothing playing'
                        : 'Playing ${music.playingTitle}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Switch.adaptive(
                  value: music.loop,
                  onChanged: music.setLoop,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...MusicService.sounds.map(
            (sound) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SoundCard(
                sound: sound,
                locked: sound.premium && !premium.isPremium,
                playing: music.playingTitle == sound.title,
                onPlay: () => music.play(sound),
                onPause: music.pause,
                onUpgrade: () => _showPremiumSheet(context, premium),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPremiumSheet(BuildContext context, PremiumService premium) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FocusFlow Premium', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Unlock every soundscape, unlimited analytics, premium themes, and future focus tools.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  premium.setDebugPremium(true);
                  Navigator.pop(context);
                },
                child: const Text('Preview Premium'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundCard extends StatelessWidget {
  final AmbientSound sound;
  final bool locked;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onUpgrade;

  const _SoundCard({
    required this.sound,
    required this.locked,
    required this.playing,
    required this.onPlay,
    required this.onPause,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(sound.icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        sound.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (sound.premium) ...[
                      const SizedBox(width: 7),
                      const Icon(CupertinoIcons.lock_fill, size: 13),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${sound.subtitle} • ${sound.durationMinutes} min',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: locked ? onUpgrade : (playing ? onPause : onPlay),
            icon: Icon(
              locked
                  ? CupertinoIcons.lock
                  : playing
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
