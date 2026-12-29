import 'package:flutter_bloc/flutter_bloc.dart';

import '../display_density.dart';
import '../display_density_store.dart';

class DisplayDensityCubit extends Cubit<DisplayDensity> {
  DisplayDensityCubit(this._store) : super(_store.read());

  final DisplayDensityStore _store;

  Future<void> selectDensity(DisplayDensity density) async {
    emit(density);
    await _store.write(density);
  }
}

