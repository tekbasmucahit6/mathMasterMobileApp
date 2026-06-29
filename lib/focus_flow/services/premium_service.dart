import 'package:flutter/foundation.dart';

import 'focus_storage_service.dart';

class PremiumService extends ChangeNotifier {
  final FocusStorageService _storage;

  PremiumService(this._storage);

  bool get isPremium => _storage.isPremium;

  bool get unlocksUnlimitedAnalytics => isPremium;
  bool get unlocksUnlimitedMusic => isPremium;
  bool get unlocksPremiumThemes => isPremium;

  Future<void> restorePurchases() async {
    await _storage.setPremiumCache(false);
    notifyListeners();
  }

  Future<void> setDebugPremium(bool value) async {
    await _storage.setPremiumCache(value);
    notifyListeners();
  }
}
