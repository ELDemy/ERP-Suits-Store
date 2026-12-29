import 'package:flutter/widgets.dart';

sealed class LocaleState {
  const LocaleState();
}

final class LocaleLoadedState extends LocaleState {
  const LocaleLoadedState(this.locale);

  final Locale locale;
}

