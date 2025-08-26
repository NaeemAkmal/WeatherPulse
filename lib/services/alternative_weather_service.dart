import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/forecast.dart';

/// Alternative weather service using WeatherAPI.com
/// Free tier: 1M calls/month
/// Sign up at: https://www.weatherapi.com/
class AlternativeWeatherService {
  // Replace with your WeatherAPI.com API key
  static const String _apiKey = 'YOUR_WEATHERAPI_KEY_HERE';
  static const String _baseUrl = 'https://api.weatherapi.com/v1';
  
  Future<Weather?> fetchWeather(double lat, double lon) async {
    final url = '$_baseUrl/current.json?key=$_apiKey&q=$lat,$lon&aqi=yes';
    
    try {
      final response = await http.get(Uri.parse(url));
      print('WeatherAPI.com response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final current = data['current'];
        final location = data['location'];
        
        return Weather(
          temp: current['temp_c'].toDouble(),
          tempMin: current['temp_c'].toDouble() - 2, // Approximation
          tempMax: current['temp_c'].toDouble() + 2, // Approximation
          description: current['condition']['text'],
          icon: _mapWeatherIcon(current['condition']['code']),
          humidity: current['humidity'],
          pressure: (current['pressure_mb'] ?? 1013).toDouble(), // Add missing pressure
          windSpeed: (current['wind_kph'] ?? 0).toDouble(), // Add missing windSpeed
          precipitation: (current['precip_mm'] ?? 0).toInt(),
          visibility: current['vis_km'].toDouble(),
          feelsLike: current['feelslike_c'].toDouble(),
          dewPoint: _calculateDewPoint(current['temp_c'], current['humidity']),
          uvIndex: current['uv'].toInt(),
          cloudCover: current['cloud'],
          date: DateTime.now(),
          sunrise: DateTime.now(), // Would need additional API call for sunrise/sunset
          sunset: DateTime.now().add(Duration(hours: 12)),
        );
      }
    } catch (e) {
      print('WeatherAPI.com error: $e');
    }
    return null;
  }
  
  /// Search cities using WeatherAPI.com
  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    final url = '$_baseUrl/search.json?key=$_apiKey&q=$query';
    
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        return data.map((item) => {
          'name': item['name'],
          'country': item['country'],
          'lat': item['lat'],
          'lon': item['lon'],
        }).toList();
      }
    } catch (e) {
      print('WeatherAPI.com search error: $e');
    }
    return [];
  }
  
  Future<List<Forecast>?> getDailyForecast(double lat, double lon) async {
    final url = '$_baseUrl/forecast.json?key=$_apiKey&q=$lat,$lon&days=5';
    
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final forecastData = data['forecast']['forecastday'] as List;
        
        List<Forecast> forecasts = [];
        
        for (var day in forecastData) {
          forecasts.add(Forecast(
            date: DateTime.parse(day['date']),
            temp: day['day']['avgtemp_c'].toDouble(),
            tempMin: day['day']['mintemp_c'].toDouble(),
            tempMax: day['day']['maxtemp_c'].toDouble(),
            description: day['day']['condition']['text'],
            icon: _mapWeatherIcon(day['day']['condition']['code']),
            humidity: day['day']['avghumidity'],
            precipitation: (day['day']['totalprecip_mm'] ?? 0).toInt(),
            visibility: day['day']['avgvis_km'].toDouble(),
            cloudCover: 50, // Average approximation
          ));
        }
        return forecasts;
      }
    } catch (e) {
      print('WeatherAPI.com forecast error: $e');
    }
    return null;
  }
  
  /// Map WeatherAPI condition codes to OpenWeatherMap-style icons
  String _mapWeatherIcon(int conditionCode) {
    // WeatherAPI.com condition codes mapping
    switch (conditionCode) {
      case 1000: return '01d'; // Sunny/Clear
      case 1003: return '02d'; // Partly cloudy
      case 1006: 
      case 1009: return '04d'; // Cloudy/Overcast
      case 1030:
      case 1135:
      case 1147: return '50d'; // Mist/Fog
      case 1063:
      case 1180:
      case 1183:
      case 1186:
      case 1189:
      case 1192:
      case 1195: return '10d'; // Rain
      case 1087:
      case 1273:
      case 1276:
      case 1279:
      case 1282: return '11d'; // Thunderstorm
      case 1066:
      case 1069:
      case 1072:
      case 1114:
      case 1117:
      case 1210:
      case 1213:
      case 1216:
      case 1219:
      case 1222:
      case 1225: return '13d'; // Snow
      default: return '01d';
    }
  }
  
  double _calculateDewPoint(double temp, int humidity) {
    double a = 17.27;
    double b = 237.7;
    double alpha = ((a * temp) / (b + temp)) + log(humidity / 100);
    return (b * alpha) / (a - alpha);
  }
}
