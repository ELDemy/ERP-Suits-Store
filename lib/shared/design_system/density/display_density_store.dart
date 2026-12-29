import 'package:shared_preferences/shared_preferences.dart';

import 'display_density.dart';

/// Persistence boundary for per-device display density preference.
///
/// Scoped per device in Phase 2; will accept an employee scope key once
/// authentication lands in Phase 3.
abstract interface class DisplayDensityStore {
  DisplayDensity read();
  Future<void> write(DisplayDensity density);
}

final class SharedPreferencesDisplayDensityStore
    implements DisplayDensityStore {
  SharedPreferencesDisplayDensityStore(this._preferences);

  static const preferenceKey = 'display_density';

  final SharedPreferences _preferences;

  @override
  DisplayDensity read() =>
      DisplayDensity.fromStorage(_preferences.getString(preferenceKey));

  @override
  Future<void> write(DisplayDensity density) =>
      _preferences.setString(preferenceKey, density.storageKey);
}

final class InMemoryDisplayDensityStore implements DisplayDensityStore {
  InMemoryDisplayDensityStore([this._current = DisplayDensity.comfortable]);

  DisplayDensity _current;

  @override
  DisplayDensity read() => _current;

  @override
  Future<void> write(DisplayDensity density) async {
    _current = density;
  }
}

