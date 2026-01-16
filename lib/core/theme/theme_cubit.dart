import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/storage_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final StorageService _storageService;

  ThemeCubit(this._storageService) 
      : super(_storageService.isDarkMode ? ThemeMode.dark : ThemeMode.light);

  void toggleTheme(bool isDark) async {
    await _storageService.setDarkMode(isDark);
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}
