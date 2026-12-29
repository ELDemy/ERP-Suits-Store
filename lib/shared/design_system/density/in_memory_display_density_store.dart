import 'display_density.dart';
import 'display_density_store.dart';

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

