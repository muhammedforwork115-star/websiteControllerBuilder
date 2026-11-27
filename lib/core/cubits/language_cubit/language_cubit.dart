import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:hive/hive.dart';
import 'package:meta/meta.dart';

part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(const LanguageState(Locale("en")));
  final Box box = Hive.box('settings');

  void loadLocale() {
    final lang = box.get('lang');

    if (lang != null) {
      emit(LanguageState(Locale(lang)));
    }
  }

  void toggleLocale() {
    if (state.locale.languageCode == 'ar') {
      box.put('lang', 'en');
      emit(const LanguageState(Locale('en')));
    } else {
      box.put('lang', 'ar');
      emit(const LanguageState(Locale('ar')));
    }
  }
}
