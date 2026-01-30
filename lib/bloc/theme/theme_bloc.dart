import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/theme/theme_data.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(LightThemeState(themeData: MyThemeDate.lightTheme)) {
    on<LoadThemeEvent>(_loadTheme);
    on<ToggleThemeEvent>(_toggleTheme);
  }
  final prefsKey='isDarkMode';

  Future<void> _loadTheme(LoadThemeEvent event,Emitter<ThemeState> emit)async{
    final prefs = await SharedPreferences.getInstance();
    final isDarkMode = prefs.getBool(prefsKey)??false;
    if(isDarkMode){
      emit(DarkThemeState(themeData: MyThemeDate.darkTheme));
    }else{
      emit(LightThemeState(themeData: MyThemeDate.lightTheme));
    }
  }

  Future<void> _toggleTheme(ToggleThemeEvent event,Emitter<ThemeState> emit)async{
    final prefs = await SharedPreferences.getInstance();
    final currentState =state;
    if(currentState is LightThemeState){
      emit(DarkThemeState(themeData: MyThemeDate.darkTheme));
      await prefs.setBool(prefsKey, true);
    }else{
      emit(LightThemeState(themeData: MyThemeDate.lightTheme));
      await prefs.setBool(prefsKey, false);
    }
  }
}
