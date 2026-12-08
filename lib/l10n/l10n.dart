import 'dart:ui' show Locale, PlatformDispatcher;
import 'package:flutter/widgets.dart' show BuildContext;

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

Locale resolveSupportedAppLocale(
  List<Locale>? deviceLocales,
  Iterable<Locale> supportedLocales,
) {
  if (deviceLocales != null) {
    for (final deviceLocale in deviceLocales) {
      for (final supported in supportedLocales) {
        if (supported.languageCode == deviceLocale.languageCode) {
          return supported;
        }
      }
    }
  }
  return const Locale('en');
}

String effectiveLocaleCode([String? languageCode]) {
  if (languageCode != null &&
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == languageCode)) {
    return languageCode;
  }
  return resolveSupportedAppLocale(
    PlatformDispatcher.instance.locales,
    AppLocalizations.supportedLocales,
  ).languageCode;
}

AppLocalizations appLocalizationsForCode([String? languageCode]) {
  return lookupAppLocalizations(Locale(effectiveLocaleCode(languageCode)));
}
