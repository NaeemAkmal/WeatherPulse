// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weatherpulse/screens/location_screen.dart';

import 'core/theme.dart';
import 'screens/home_screen.dart';
import 'screens/daily_forecast_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/settings_screen.dart';
import 'providers/city_provider.dart';
import 'providers/weather_provider.dart';

class WeatherPulseApp extends StatelessWidget {
  const WeatherPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeatherPulse',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark, // Force dark mode to match our UI
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/forecast': (context) => const ForecastScreen(),
        '/locations': (context) => const LocationsScreen(),
        '/menu': (context) => const MenuScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
