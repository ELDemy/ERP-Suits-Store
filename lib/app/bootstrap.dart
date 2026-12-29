import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/di/injection.dart';
import '../core/sync/flutter_secure_token_storage.dart';
import '../core/sync/supabase_secure_local_storage.dart';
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
  await dotenv.load(isOptional: true);
  final config = AppConfig.fromEnvironment(isRelease: kReleaseMode);
  final prefs = await SharedPreferences.getInstance();

  SupabaseClient? supabaseClient;
  if (config.hasSupabaseConfig) {
    final secureStorage = const FlutterSecureTokenStorage();
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabaseAnonKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: SupabaseSecureLocalStorage(secureStorage),
      ),
    );
    supabaseClient = Supabase.instance.client;
  }

  final container = GetIt.asNewInstance();
  registerDependencies(
    container,
    prefs: prefs,
    supabaseClient: supabaseClient,
  );
  runApp(
    FiveStarApp(
      config: config,
      container: container,
    ),
  );
}
