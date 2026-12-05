import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which statuses the user has saved, so the grid can mark them.
///
/// Statuses are identified by file name (WhatsApp gives each status a unique
/// name). Saving again is always allowed; this only drives the "saved" tick.
/// [saved] notifies listeners so the UI updates as soon as something is saved.
class SavedStatusStore {
  static const String _prefsKey = 'savedStatusKeys';

  final SharedPreferences prefs;
  final ValueNotifier<Set<String>> saved;

  SavedStatusStore({required this.prefs})
      : saved = ValueNotifier(
            (prefs.getStringList(_prefsKey) ?? const <String>[]).toSet());

  static String keyFor(String path) => path.split('/').last;

  bool isSaved(String path) => saved.value.contains(keyFor(path));

  Future<void> markSaved(String path) async {
    final key = keyFor(path);
    if (saved.value.contains(key)) return;
    await _update({...saved.value, key});
  }

  /// Forgets statuses that are no longer available (expired), so the stored
  /// set doesn't grow forever.
  Future<void> retainOnly(Iterable<String> currentPaths) async {
    final current = currentPaths.map(keyFor).toSet();
    final next = saved.value.intersection(current);
    if (next.length != saved.value.length) await _update(next);
  }

  Future<void> _update(Set<String> next) async {
    saved.value = next;
    await prefs.setStringList(_prefsKey, next.toList());
  }
}
