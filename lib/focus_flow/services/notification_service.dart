import '../models/focus_models.dart';

class NotificationService {
  Future<void> notifySessionComplete(FocusMode mode) async {
    // Swap this adapter for flutter_local_notifications when the native
    // package is added. Keeping the call site isolated avoids UI rewrites.
    final next = mode == FocusMode.pomodoro
        ? 'Time for a short break.'
        : 'Ready for your next focus session.';
    // ignore: avoid_print
    print('${mode.completionTitle}: $next');
  }
}
