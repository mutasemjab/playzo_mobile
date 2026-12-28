import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Settings = ({bool arabic, bool dark});

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._prefs)
    : super((
        arabic: _prefs.getBool('ar') ?? true,
        dark: _prefs.getBool('night') ?? true,
      ));
  final SharedPreferences _prefs;
  Future<void> language(bool ar) async {
    emit((arabic: ar, dark: state.dark));
    await _prefs.setBool('ar', ar);
  }

  Future<void> theme(bool dark) async {
    emit((arabic: state.arabic, dark: dark));
    await _prefs.setBool('night', dark);
  }
}
