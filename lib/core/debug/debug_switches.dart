import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.g.dart';

/// Knobs for the mock API, so a reviewer can see every state on purpose. No random errors.
///
/// The two "fail next" switches are one-shot: they fire on the next matching call and then turn
/// themselves off, so Retry works straight after.
class DebugSwitches extends ChangeNotifier {
  /// The brief's delay. Kept for every call so the skeleton is visible for the full 5 s.
  static const normalDelay = Duration(seconds: 5);

  /// For quick manual testing.
  static const shortDelay = Duration(milliseconds: 500);

  bool _failNextLoad = false;
  bool _failNextSave = false;
  bool _emptyResponse = false;
  Duration _delay = normalDelay;

  bool get failNextLoad => _failNextLoad;
  bool get failNextSave => _failNextSave;
  bool get emptyResponse => _emptyResponse;
  Duration get delay => _delay;

  set failNextLoad(bool value) => _update(() => _failNextLoad = value);
  set failNextSave(bool value) => _update(() => _failNextSave = value);
  set emptyResponse(bool value) => _update(() => _emptyResponse = value);
  set delay(Duration value) => _update(() => _delay = value);

  /// True once if "fail next load" is on, and turns it off.
  bool takeFailNextLoad() {
    if (!_failNextLoad) return false;
    failNextLoad = false;
    return true;
  }

  /// True once if "fail next save" is on, and turns it off.
  bool takeFailNextSave() {
    if (!_failNextSave) return false;
    failNextSave = false;
    return true;
  }

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }
}

/// One set of switches for the whole app run; the mock API and the debug sheet share it.
@Riverpod(keepAlive: true)
DebugSwitches debugSwitches(Ref ref) {
  final switches = DebugSwitches();
  ref.onDispose(switches.dispose);
  return switches;
}
