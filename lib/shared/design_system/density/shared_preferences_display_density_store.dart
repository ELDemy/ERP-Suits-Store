import 'package:shared_preferences/shared_preferences.dart';

import 'display_density.dart';
import 'display_density_store.dart';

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

