import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Languages Koo is offered in, with each language's own name for itself.
const appLanguages = <String, String>{
  'en': 'English',
  'am': 'አማርኛ',
  'om': 'Afaan Oromoo',
};

extension L10nContext on BuildContext {
  /// The app's text in the chosen language: `context.l10n.save`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Text for code that has no [BuildContext] (form validators, error messages,
/// date formatting). Kept in step with the app's language by [KooLocalizations.track].
class KooLocalizations {
  KooLocalizations._();
  static AppLocalizations _current = lookupAppLocalizations(const Locale('en'));
  static AppLocalizations get current => _current;

  /// Call from MaterialApp.builder so [current] follows the language on screen.
  static void track(BuildContext context) {
    final strings = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    if (strings != null) _current = strings;
  }

  /// For tests.
  static void use(Locale locale) => _current = lookupAppLocalizations(locale);

  static const supportedLocales = AppLocalizations.supportedLocales;

  /// Flutter ships Material/Cupertino text (date pickers, "Paste", tooltips)
  /// for Amharic but not Afaan Oromo; for Oromo those few built-in labels
  /// fall back to English while all of Koo's own text is translated.
  static const delegates = <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    _EnglishFallback<MaterialLocalizations>(
      GlobalMaterialLocalizations.delegate,
    ),
    _EnglishFallback<CupertinoLocalizations>(
      GlobalCupertinoLocalizations.delegate,
    ),
  ];
}

class _EnglishFallback<T> extends LocalizationsDelegate<T> {
  const _EnglishFallback(this.base);
  final LocalizationsDelegate<T> base;

  @override
  bool isSupported(Locale locale) =>
      !base.isSupported(locale) &&
      AppLocalizations.supportedLocales.any(
        (l) => l.languageCode == locale.languageCode,
      );

  @override
  Future<T> load(Locale locale) => base.load(const Locale('en'));

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;
}
