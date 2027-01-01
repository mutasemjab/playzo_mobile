import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/environment.dart';
import 'data/client.dart';
import 'data/firebase_push.dart';
import 'data/live_api.dart';
import 'data/notices_api.dart';
import 'features/notifications/notice_cubit.dart';
import 'data/accounts_api.dart';
import 'data/arena_api.dart';
import 'data/catalog_api.dart';
import 'data/peer_link.dart';
import 'data/studio_api.dart';
import 'features/settings/settings_cubit.dart';
import 'ui/kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'flag-icons',
    ], await rootBundle.loadString('assets/flags/LICENSE.txt'));
    for (final font in ['Alexandria', 'Outfit', 'Phosphor']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-LICENSE.txt'));
    }
  });
  final env = Environment.load();
  if (env == null) {
    runApp(const InvalidConfig());
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsCubit(
    prefs,
    device: PlatformDispatcher.instance.locale.languageCode,
  );
  final client = Client(
    env,
    EncryptedVault(env.api.origin),
    () => settings.state.lang,
  );
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: env),
        RepositoryProvider<Accounts>(create: (_) => AccountsApi(client)),
        RepositoryProvider<Catalog>(create: (_) => CatalogApi(client, prefs)),
        RepositoryProvider<Arena>(create: (_) => ArenaApi(client)),
        RepositoryProvider<Live>(create: (_) => LiveApi(client)),
        RepositoryProvider<LinkFactory>.value(value: RtcLink.new),
        RepositoryProvider<Studio>(create: (_) => StudioApi(client)),
      ],
      child: BlocProvider(
        create: (_) => NoticeCubit(
          NoticesApi(client),
          FirebasePush(),
          LocalDevicePreferences(prefs, env.api.origin),
        ),
        child: BlocProvider.value(value: settings, child: const PlayzoApp()),
      ),
    ),
  );
}
