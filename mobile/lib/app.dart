import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'localization/app_localizations.dart';
import 'screens/onboarding.dart';
import 'services/auth_service.dart';
import 'services/report_service.dart';
import 'theme/app_theme.dart';

abstract interface class LocaleStore {
  Future<String?> readLanguageCode();
  Future<void> writeLanguageCode(String languageCode);
}

class SharedPreferencesLocaleStore implements LocaleStore {
  static const _preferenceKey = 'app_locale';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> readLanguageCode() => _preferences.getString(_preferenceKey);

  @override
  Future<void> writeLanguageCode(String languageCode) =>
      _preferences.setString(_preferenceKey, languageCode);
}

class KumbhConnectApp extends StatefulWidget {
  const KumbhConnectApp({
    super.key,
    this.home = const SplashScreen(),
    this.localeStore,
  });

  final Widget home;
  final LocaleStore? localeStore;

  @override
  State<KumbhConnectApp> createState() => _KumbhConnectAppState();
}

class _KumbhConnectAppState extends State<KumbhConnectApp> {
  late final LocaleStore _localeStore =
      widget.localeStore ?? SharedPreferencesLocaleStore();
  Locale _locale = AppLanguages.english.locale;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreLocale());
  }

  Future<void> _restoreLocale() async {
    try {
      final languageCode = await _localeStore.readLanguageCode();
      if (!mounted || languageCode == null) return;
      final restored = AppLanguages.fromCode(languageCode).locale;
      if (restored != _locale) setState(() => _locale = restored);
    } on Exception {
      // Keep the default locale when platform preferences are unavailable.
    }
  }

  Future<void> _persistLocale(Locale locale) async {
    try {
      await _localeStore.writeLanguageCode(locale.languageCode);
    } on Exception {
      // The in-memory locale still updates immediately.
    }
  }

  void _setLocale(Locale locale) {
    if (_locale == locale) return;
    setState(() => _locale = locale);
    unawaited(_persistLocale(locale));
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ReportService()),
      ],
      child: AppLocaleScope(
        locale: _locale,
        onLocaleChanged: _setLocale,
        child: MaterialApp(
          onGenerateTitle: (context) => context.l10n.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: _locale,
          supportedLocales: AppLanguages.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: widget.home,
        ),
      ),
    );
  }
}

class MyApp extends KumbhConnectApp {
  const MyApp({super.key});
}
