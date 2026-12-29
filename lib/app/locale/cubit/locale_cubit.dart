import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleLoadedState(Locale('ar')));

  void selectLanguage(Locale locale) => emit(LocaleLoadedState(locale));
}

