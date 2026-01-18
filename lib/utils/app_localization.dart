import 'package:flutter/material.dart';
import '../l10n/en.dart';
import '../l10n/hi.dart';
import '../l10n/mr.dart';

class AppLocalization {
  final Locale locale;

  AppLocalization(this.locale);

  static Map<String, Map<String, String>>  _localizedValues = {
    'en': en,
    'hi': hi,
    'mr': mr,
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}
