import 'package:flutter/cupertino.dart';

import '../models/focus_models.dart';
import 'focus_storage_service.dart';

class MusicService extends ChangeNotifier {
  final FocusStorageService _storage;

  MusicService(this._storage);

  String? _playingTitle;
  bool _loop = true;

  static const sounds = [
    AmbientSound(
      title: 'Rain',
      subtitle: 'Soft window rain',
      icon: CupertinoIcons.cloud_rain,
      premium: false,
      durationMinutes: 60,
    ),
    AmbientSound(
      title: 'Forest',
      subtitle: 'Leaves and distant air',
      icon: CupertinoIcons.leaf_arrow_circlepath,
      premium: false,
      durationMinutes: 45,
    ),
    AmbientSound(
      title: 'Ocean',
      subtitle: 'Low rolling shore',
      icon: CupertinoIcons.drop,
      premium: false,
      durationMinutes: 50,
    ),
    AmbientSound(
      title: 'Cafe',
      subtitle: 'Warm room ambience',
      icon: CupertinoIcons.chat_bubble_2,
      premium: false,
      durationMinutes: 40,
    ),
    AmbientSound(
      title: 'White Noise',
      subtitle: 'Clean steady texture',
      icon: CupertinoIcons.waveform,
      premium: false,
      durationMinutes: 90,
    ),
    AmbientSound(
      title: 'Thunder',
      subtitle: 'Distant storm bed',
      icon: CupertinoIcons.cloud_bolt_rain,
      premium: true,
      durationMinutes: 55,
    ),
    AmbientSound(
      title: 'Fireplace',
      subtitle: 'Slow ember crackle',
      icon: CupertinoIcons.flame,
      premium: true,
      durationMinutes: 70,
    ),
    AmbientSound(
      title: 'Night',
      subtitle: 'Quiet midnight field',
      icon: CupertinoIcons.moon_stars,
      premium: true,
      durationMinutes: 65,
    ),
    AmbientSound(
      title: 'Deep Space',
      subtitle: 'Weightless low drone',
      icon: CupertinoIcons.sparkles,
      premium: true,
      durationMinutes: 80,
    ),
  ];

  String? get playingTitle => _playingTitle;
  bool get loop => _loop;

  Future<void> play(AmbientSound sound) async {
    _playingTitle = sound.title;
    await _storage.setSelectedMusic(sound.title);
    notifyListeners();
  }

  void pause() {
    _playingTitle = null;
    notifyListeners();
  }

  void setLoop(bool value) {
    _loop = value;
    notifyListeners();
  }
}
