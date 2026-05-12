import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/settings_service.dart';
import 'package:scan__vind/services/quick_stash_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/supabase/supabase_config.dart';
import 'theme.dart';
import 'nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final s = LocationService();
            s.loadLocations();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = ContainerService();
            s.loadContainers();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = ItemService();
            s.loadItems();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = QuickStashService();
            s.load();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = ScannedDocumentService();
            s.load();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = SettingsService();
            s.init();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = SubscriptionService();
            // Fire-and-forget init; it will notify listeners when done.
            s.init();
            return s;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final s = TagService();
            s.load();
            return s;
          },
        ),
      ],
      child: Consumer<SettingsService>(
        builder: (context, settings, _) => MaterialApp.router(
          title: 'Scan & Vind',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
