import 'display_density.dart';

/// Persistence boundary for per-device display density preference.
abstract interface class DisplayDensityStore {
  DisplayDensity read();
  Future<void> write(DisplayDensity density);
}
