import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/di/injection.dart';
import 'app.dart';
import 'config/app_config.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'assets/fonts/ibm_plex_sans_arabic/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['IBM Plex Sans Arabic'], license);
  });
  final prefs = await SharedPreferences.getInstance();
  final container = GetIt.asNewInstance();
  registerDependencies(container, prefs: prefs);
  runApp(
    FiveStarApp(
      config: AppConfig.fromEnvironment(isRelease: kReleaseMode),
      container: container,
    ),
  );
}
