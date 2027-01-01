import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Settings = ({String lang, bool dark, bool live});

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._prefs, {String device = 'en'})
    : super((
        lang: _saved(_prefs) ?? (languages.containsKey(device) ? device : 'en'),
        dark: _prefs.getBool('night') ?? true,
        live: _prefs.getBool('live') ?? true,
      ));

  /// Each language is listed by its own name.
  static const languages = {
    'ar': 'العربية',
    'en': 'English',
    'zh': '中文',
    'hi': 'हिन्दी',
    'es': 'Español',
    'fr': 'Français',
    'bn': 'বাংলা',
    'pt': 'Português',
    'ru': 'Русский',
    'ur': 'اردو',
    'id': 'Bahasa Indonesia',
    'de': 'Deutsch',
  };
  final SharedPreferences _prefs;

  static String? _saved(SharedPreferences prefs) {
    final lang = prefs.getString('lang');
    if (languages.containsKey(lang)) return lang;
    // Versions with two languages stored a single flag.
    return switch (prefs.getBool('ar')) {
      true => 'ar',
      false => 'en',
      null => null,
    };
  }

  Future<void> language(String lang) async {
    emit((lang: lang, dark: state.dark, live: state.live));
    await _prefs.setString('lang', lang);
  }

  Future<void> theme(bool dark) async {
    emit((lang: state.lang, dark: dark, live: state.live));
    await _prefs.setBool('night', dark);
  }

  Future<void> watchable(bool live) async {
    emit((lang: state.lang, dark: state.dark, live: live));
    await _prefs.setBool('live', live);
  }
}
