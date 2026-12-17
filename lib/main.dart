import 'l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  runApp(const ProviderScope(child: GymgressApp()));
}

class GymgressApp extends ConsumerStatefulWidget {
  const GymgressApp({super.key});

  @override
  ConsumerState<GymgressApp> createState() => _GymgressAppState();
}

class _GymgressAppState extends ConsumerState<GymgressApp> {
  final _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color? color(String key) => ref.watch(colorSettingProvider(key)).value;
    final accent = color(accentSettingKey);
    return MaterialApp.router(
      title: 'Gymgress',
      locale: switch (ref.watch(languageProvider).value) {
        final code? => Locale(code),
        null => null,
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // Незнакомый язык телефона → английский.
      localeListResolutionCallback: (preferred, supported) {
        for (final locale in preferred ?? const <Locale>[]) {
          for (final s in supported) {
            if (s.languageCode == locale.languageCode) return s;
          }
        }
        return const Locale('en');
      },
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, accent: accent, bg: color(lightBgSettingKey)),
      darkTheme: buildTheme(Brightness.dark, accent: accent, bg: color(darkBgSettingKey)),
      themeAnimationDuration: const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeInOutCubic,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      routerConfig: _router,
    );
  }
}
