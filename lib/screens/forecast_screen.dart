// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../providers/city_provider.dart';
import '../core/theme.dart';
import '../models/weather.dart';
import 'package:intl/intl.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  List<Weather> forecastData = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    try {
      final cityProvider = context.read<CityProvider>();
      final weatherProvider = context.read<WeatherProvider>();

      await weatherProvider.fetchWeatherForecast(cityProvider.selectedCity);
      setState(() {
        forecastData = weatherProvider.forecastData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load forecast data';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cityProvider = context.watch<CityProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryColor.withOpacity(0.2),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_rounded,
                          color: AppTheme.primaryColor,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '7-Day Forecast',
                            style: TextStyle(
                              color: AppTheme.textColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            cityProvider.selectedCity.name,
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
                        color: AppTheme.secondaryColor.withOpacity(0.2),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: AppTheme.secondaryColor,
                          size: 20,
                        ),
                        onPressed: _loadForecast,
                      ),
                    ),
                  ],
                ),
              ),

              // Forecast Content
              Expanded(
                child: isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Loading forecast...',
                              style: TextStyle(
                                color: AppTheme.textSecondaryColor,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 64,
                              color: AppTheme.textSecondaryColor,
                            ),
                            SizedBox(height: 16),
                            Text(
                              errorMessage,
                              style: TextStyle(
                                color: AppTheme.textSecondaryColor,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadForecast,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: forecastData.length,
                        itemBuilder: (context, index) {
                          final weather = forecastData[index];
                          final isToday = index == 0;
                          final date = DateTime.now().add(
                            Duration(days: index),
                          );

                          return Container(
                            margin: EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              gradient: isToday
                                  ? AppTheme.gradientPrimary
                                  : null,
                              color: isToday
                                  ? null
                                  : AppTheme.cardColor.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isToday
                                    ? Colors.transparent
                                    : AppTheme.primaryColor.withOpacity(0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isToday
                                      ? AppTheme.primaryColor.withOpacity(0.3)
                                      : Colors.black.withOpacity(0.1),
                                  blurRadius: isToday ? 15 : 8,
                                  spreadRadius: isToday ? 1 : 0,
                                  offset: Offset(0, isToday ? 5 : 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  // Date Column
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isToday
                                              ? 'Today'
                                              : DateFormat('EEEE').format(date),
                                          style: TextStyle(
                                            color: isToday
                                                ? Colors.white
                                                : AppTheme.textColor,
                                            fontSize: isToday ? 18 : 16,
                                            fontWeight: isToday
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          DateFormat('MMM dd').format(date),
                                          style: TextStyle(
                                            color: isToday
                                                ? Colors.white.withOpacity(0.8)
                                                : AppTheme.textSecondaryColor,
                                            fontSize: 12,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Weather Icon
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isToday
                                          ? Colors.white.withOpacity(0.2)
                                          : AppTheme.primaryColor.withOpacity(
                                              0.1,
                                            ),
                                    ),
                                    child: _getWeatherIcon(weather.icon),
                                  ),

                                  SizedBox(width: 16),

                                  // Weather Details
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          weather.description.toUpperCase(),
                                          style: TextStyle(
                                            color: isToday
                                                ? Colors.white.withOpacity(0.9)
                                                : AppTheme.textSecondaryColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.thermostat_rounded,
                                              color: isToday
                                                  ? Colors.white.withOpacity(
                                                      0.8,
                                                    )
                                                  : AppTheme.primaryColor,
                                              size: 16,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '${weather.temp.round()}°',
                                              style: TextStyle(
                                                color: isToday
                                                    ? Colors.white
                                                    : AppTheme.textColor,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.water_drop_rounded,
                                              color: isToday
                                                  ? Colors.white.withOpacity(
                                                      0.7,
                                                    )
                                                  : AppTheme.accentColor,
                                              size: 14,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '${weather.humidity}%',
                                              style: TextStyle(
                                                color: isToday
                                                    ? Colors.white.withOpacity(
                                                        0.8,
                                                      )
                                                    : AppTheme
                                                          .textSecondaryColor,
                                                fontSize: 12,
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Icon(
                                              Icons.air_rounded,
                                              color: isToday
                                                  ? Colors.white.withOpacity(
                                                      0.7,
                                                    )
                                                  : AppTheme.secondaryColor,
                                              size: 14,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '${weather.windSpeed.toStringAsFixed(1)} km/h',
                                              style: TextStyle(
                                                color: isToday
                                                    ? Colors.white.withOpacity(
                                                        0.8,
                                                      )
                                                    : AppTheme
                                                          .textSecondaryColor,
                                                fontSize: 12,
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
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getWeatherIcon(String iconCode) {
    IconData iconData;
    Color iconColor;

    switch (iconCode.substring(0, 2)) {
      case '01': // clear sky
        iconData = Icons.wb_sunny_rounded;
        iconColor = Colors.orange;
        break;
      case '02': // few clouds
      case '03': // scattered clouds
      case '04': // broken clouds
        iconData = Icons.cloud_rounded;
        iconColor = Colors.grey[300]!;
        break;
      case '09': // shower rain
      case '10': // rain
        iconData = Icons.grain_rounded;
        iconColor = Colors.blue[300]!;
        break;
      case '11': // thunderstorm
        iconData = Icons.flash_on_rounded;
        iconColor = Colors.yellow[700]!;
        break;
      case '13': // snow
        iconData = Icons.ac_unit_rounded;
        iconColor = Colors.white;
        break;
      case '50': // mist
        iconData = Icons.blur_on_rounded;
        iconColor = Colors.grey[400]!;
        break;
      default:
        iconData = Icons.wb_sunny_rounded;
        iconColor = Colors.orange;
    }

    return Icon(
      iconData,
      color: iconColor,
      size: 28,
      shadows: [Shadow(color: iconColor.withOpacity(0.5), blurRadius: 8)],
    );
  }
}
