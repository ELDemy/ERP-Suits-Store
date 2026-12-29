import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../shared/design_system/app_theme.dart';
import 'config/app_config.dart';
import 'locale/cubit/locale_cubit.dart';
import 'locale/cubit/locale_state.dart';
import 'router/app_router.dart';

class FiveStarApp extends StatefulWidget {
  const FiveStarApp({super.key, required this.config, required this.container});

  final AppConfig config;
  final GetIt container;

  @override
  State<FiveStarApp> createState() => _FiveStarAppState();
}

class _FiveStarAppState extends State<FiveStarApp> {
  late final _router = createAppRouter(widget.config, widget.container);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => widget.container<LocaleCubit>(),
    child: BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, state) {
        final locale = switch (state) {
          LocaleLoadedState(:final locale) => locale,
        };
        return ScreenUtilInit(
          designSize: const Size(1920, 1080),
          rebuildFactor: RebuildFactors.size,
          builder: (_, _) => MaterialApp.router(
            title: widget.config.brandName,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              GlobalMaterialLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: buildAppTheme(),
            routerConfig: _router,
          ),
        );
      },
    ),
  );
}
