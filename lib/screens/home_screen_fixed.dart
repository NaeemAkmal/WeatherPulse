// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../models/city.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../core/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  WeatherService weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeWeatherData();
      }
    });
  }

  void _initializeWeatherData() async {
    final cityProvider = Provider.of<CityProvider>(context, listen: false);
    final weatherProvider = Provider.of<WeatherProvider>(
      context,
      listen: false,
    );

    Weather? existingWeather = weatherProvider.getWeather(
      cityProvider.selectedCity,
    );

    if (existingWeather != null) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    } else {
      await _loadWeather();
    }
  }

  Future<void> _loadWeather() async {
    final cityProvider = Provider.of<CityProvider>(context, listen: false);
    final weatherProvider = Provider.of<WeatherProvider>(
      context,
      listen: false,
    );

    try {
      await weatherProvider.fetchAllWeather(cityProvider.cities);
      City currentCity = cityProvider.selectedCity;
      final hourlyData = await weatherService.getHourlyForecast(
        currentCity.lat,
        currentCity.lon,
      );
      if (hourlyData != null) {}
    } catch (e) {
      print('Error loading weather: $e');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var cityProvider = Provider.of<CityProvider>(context);
    var weatherProvider = Provider.of<WeatherProvider>(context);

    City currentCity = cityProvider.selectedCity;
    Weather? weather = weatherProvider.getWeather(currentCity);

    if (_loading || weather == null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [AppTheme.neonGlow],
                  ),
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                    strokeWidth: 3,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Loading Weather Data...',
                  style: TextStyle(
                    color: AppTheme.textSecondaryColor,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Top Header with Glass Effect
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.glassMorphism,
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryColor.withOpacity(0.2),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.menu_rounded,
                            color: AppTheme.primaryColor,
                            size: 24,
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/menu'),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              currentCity.name,
                              style: TextStyle(
                                color: AppTheme.textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              DateFormat('EEE, MMM dd').format(DateTime.now()),
                              style: TextStyle(
                                color: AppTheme.textSecondaryColor,
                                fontSize: 14,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.gradientPrimary,
                          boxShadow: [AppTheme.neonGlow],
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.location_city_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/locations'),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Weather Display
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppTheme.gradientPrimary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 1,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Weather Icon Container
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Center(child: _getWeatherIcon(weather.icon, 50)),
                      ),
                      const SizedBox(width: 24),
                      // Temperature and Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${weather.temp.round()}°',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 56,
                                fontWeight: FontWeight.w200,
                                height: 1.0,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getWeatherStatus(weather.description),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.thermostat,
                                  color: Colors.white.withOpacity(0.7),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${weather.tempMax.round()}° / ${weather.tempMin.round()}°',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: Colors.white.withOpacity(0.7),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Feels like ${weather.feelsLike.round()}°',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Weather Stats Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.glassMorphism,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Weather Details',
                        style: TextStyle(
                          color: AppTheme.textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatItem(
                            'Humidity',
                            '${weather.humidity}%',
                            Icons.water_drop_rounded,
                          ),
                          _buildStatItem(
                            'Visibility',
                            '${weather.visibility}km',
                            Icons.visibility_rounded,
                          ),
                          _buildStatItem(
                            'UV Index',
                            '${weather.uvIndex}',
                            Icons.wb_sunny_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatItem(
                            'Feels Like',
                            '${weather.feelsLike.round()}°',
                            Icons.thermostat_rounded,
                          ),
                          _buildStatItem(
                            'Cloud Cover',
                            '${weather.cloudCover}%',
                            Icons.cloud_rounded,
                          ),
                          _buildStatItem(
                            'Dew Point',
                            '${weather.dewPoint.round()}°',
                            Icons.grain_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getWeatherIcon(String iconCode, double size) {
    IconData iconData;
    Color iconColor = Colors.orange;

    switch (iconCode.substring(0, 2)) {
      case '01':
        iconData = Icons.wb_sunny;
        iconColor = Colors.orange;
        break;
      case '02':
      case '03':
      case '04':
        iconData = Icons.cloud;
        iconColor = Colors.grey;
        break;
      case '09':
      case '10':
        iconData = Icons.grain;
        iconColor = Colors.blue;
        break;
      case '11':
        iconData = Icons.flash_on;
        iconColor = Colors.yellow;
        break;
      case '13':
        iconData = Icons.ac_unit;
        iconColor = Colors.white;
        break;
      case '50':
        iconData = Icons.blur_on;
        iconColor = Colors.grey;
        break;
      default:
        iconData = Icons.wb_sunny;
    }

    return Icon(iconData, color: iconColor, size: size);
  }

  String _getWeatherStatus(String description) {
    return description
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.gradientAccent,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: AppTheme.textColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
