import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  var isDarkMode = true.obs;
  var currentLocale = const Locale('en', 'US').obs;
  final storage = GetStorage();

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);

    storage.write('isDarkMode', isDarkMode.value);
  }

  void changeLanguage(String languageCode) {
    final newLocale = languageCode == 'ar'
        ? const Locale('ar', 'SA')
        : const Locale('en', 'US');

    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);

    storage.write('languageCode', languageCode);
  }

  @override
  void onInit() {
    super.onInit();

    final savedTheme = storage.read('isDarkMode');
    if (savedTheme != null) {
      isDarkMode.value = savedTheme;
      Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    }

    final savedLanguage = storage.read('languageCode');
    if (savedLanguage != null) {
      final locale = savedLanguage == 'ar'
          ? const Locale('ar', 'SA')
          : const Locale('en', 'US');
      currentLocale.value = locale;
      Get.updateLocale(locale);
    }
  }

  ThemeData get currentTheme {
    return isDarkMode.value ? darkTheme : lightTheme;
  }

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primarySwatch: Colors.deepPurple,
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        labelStyle: TextStyle(color: Colors.deepPurple),
        prefixIconColor: Colors.deepPurple,
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primarySwatch: Colors.deepPurple,
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E1E2C),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        labelStyle: TextStyle(color: Colors.white70),
        prefixIconColor: Colors.deepPurple,
      ),
    );
  }
}
