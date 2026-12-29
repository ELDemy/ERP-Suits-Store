import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suits_store/shared/design_system/density/cubit/display_density_cubit.dart';
import 'package:suits_store/shared/design_system/density/display_density.dart';
import 'package:suits_store/shared/design_system/density/shared_preferences_display_density_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to comfortable when no preference is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = DisplayDensityCubit(
      SharedPreferencesDisplayDensityStore(prefs),
    );
    expect(cubit.state, DisplayDensity.comfortable);
    expect(DisplayDensity.compact.minRowHeight, 44);
    expect(DisplayDensity.comfortable.minRowHeight, 56);
    expect(DisplayDensity.spacious.minRowHeight, 68);
    await cubit.close();
  });

  test('falls back to comfortable for unknown persisted value', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesDisplayDensityStore.preferenceKey: 'ultra_dense',
    });
    final prefs = await SharedPreferences.getInstance();
    final store = SharedPreferencesDisplayDensityStore(prefs);
    expect(store.read(), DisplayDensity.comfortable);
  });

  test('loads saved density and persists updates to SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesDisplayDensityStore.preferenceKey: 'spacious',
    });
    final prefs = await SharedPreferences.getInstance();
    final store = SharedPreferencesDisplayDensityStore(prefs);
    final cubit = DisplayDensityCubit(store);
    expect(cubit.state, DisplayDensity.spacious);

    await cubit.selectDensity(DisplayDensity.compact);
    expect(cubit.state, DisplayDensity.compact);
    expect(
      prefs.getString(SharedPreferencesDisplayDensityStore.preferenceKey),
      'compact',
    );
    await cubit.close();
  });
}

