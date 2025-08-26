// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../models/city.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();
  final Map<String, Weather?> _weatherMap = {};
  final Map<String, DateTime> _lastFetchTime = {};
  final List<Weather> _forecastData = [];
  bool _isLoading = false;
  String? _error;

  Map<String, Weather?> get weatherMap => _weatherMap;
  List<Weather> get forecastData => _forecastData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cache duration - 5 minutes
  static const Duration _cacheTimeout = Duration(minutes: 5);

  Future<void> fetchAllWeather(List<City> cities) async {
    if (_isLoading) return; // Prevent multiple simultaneous calls

    _isLoading = true;
    _error = null;

    try {
      for (var city in cities) {
        final lastFetch = _lastFetchTime[city.name];
        final shouldUpdate =
            lastFetch == null ||
            DateTime.now().difference(lastFetch) > _cacheTimeout ||
            _weatherMap[city.name] == null;

        if (shouldUpdate) {
          print('Fetching weather for ${city.name}');
          final w = await _service.fetchWeather(city.lat, city.lon);
          _weatherMap[city.name] = w;
          _lastFetchTime[city.name] = DateTime.now();
        } else {
          print('Using cached weather for ${city.name}');
        }
      }
    } catch (e) {
      print('Error fetching weather: $e');
      _error = 'Failed to fetch weather data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherForCity(City city) async {
    final lastFetch = _lastFetchTime[city.name];
    final shouldUpdate =
        lastFetch == null ||
        DateTime.now().difference(lastFetch) > _cacheTimeout ||
        _weatherMap[city.name] == null;

    if (!shouldUpdate) {
      return;
    }

    try {
      final w = await _service.fetchWeather(city.lat, city.lon);
      _weatherMap[city.name] = w;
      _lastFetchTime[city.name] = DateTime.now();
      notifyListeners();
    } catch (e) {
      print('Error fetching weather for ${city.name}: $e');
    }
  }

  Weather? getWeather(City city) => _weatherMap[city.name];

  Future<void> fetchWeatherForecast(City city) async {
    try {
      print('Fetching 7-day forecast for ${city.name}');
      final forecast = await _service.fetchForecast(city.lat, city.lon);
      _forecastData.clear();
      _forecastData.addAll(forecast);
      notifyListeners();
    } catch (e) {
      print('Error fetching forecast for ${city.name}: $e');
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
