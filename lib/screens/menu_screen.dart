import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../core/theme.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cityProvider = Provider.of<CityProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final selectedCity = cityProvider.selectedCity;
    final weather = weatherProvider.getWeather(selectedCity);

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
          child: Column(
            children: [
              // Header with weather info and glass effect
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.glassMorphism,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryColor.withValues(alpha: 0.2),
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
                        Expanded(
                          child: Center(
                            child: Text(
                              'Location Manager',
                              style: TextStyle(
                                color: AppTheme.textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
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
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: () {}, // Already on menu screen
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Current weather info
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.gradientSecondary,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accentColor.withValues(alpha: 0.3),
                                blurRadius: 15,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: _getWeatherIcon(weather?.icon ?? '01d', 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedCity.name,
                                style: TextStyle(
                                  color: AppTheme.textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                weather != null
                                    ? '${weather.temp.round()}° · ${weather.description}'
                                    : 'Loading...',
                                style: TextStyle(
                                  color: AppTheme.textSecondaryColor,
                                  fontSize: 14,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              Text(
                                DateFormat('EEE, MMM dd').format(DateTime.now()),
                                style: TextStyle(
                                  color: AppTheme.textSecondaryColor,
                                  fontSize: 12,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (weather != null)
                          Text(
                            '${weather.tempMax.round()}° / ${weather.tempMin.round()}°',
                            style: TextStyle(
                              color: AppTheme.textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Cities List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // Display all cities with glass morphism cards
                    ...cityProvider.cities.map((city) {
                      final cityWeather = weatherProvider.getWeather(city);
                      bool isSelected = cityProvider.isCitySelected(city);
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? AppTheme.gradientPrimary
                              : null,
                          color: isSelected
                              ? null
                              : AppTheme.cardColor.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : AppTheme.primaryColor.withValues(alpha: 0.2),
                            width: 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                    offset: Offset(0, 4),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              cityProvider.selectCity(city);
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.2)
                                          : AppTheme.primaryColor.withValues(alpha: 0.1),
                                    ),
                                    child: _getWeatherIcon(
                                      cityWeather?.icon ?? '01d',
                                      24,
                                      isSelected,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          city.name,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.textColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        Text(
                                          cityWeather != null
                                              ? '${cityWeather.temp.round()}° · ${cityWeather.description}'
                                              : 'Loading...',
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white.withValues(alpha: 0.8)
                                                : AppTheme.textSecondaryColor,
                                            fontSize: 13,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        cityWeather != null
                                            ? '${cityWeather.tempMax.round()}°'
                                            : '--',
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        cityWeather != null
                                            ? '${cityWeather.tempMin.round()}°'
                                            : '--',
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white.withValues(alpha: 0.7)
                                              : AppTheme.textSecondaryColor,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 16),

                    // Add City Button with glass effect
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppTheme.gradientSecondary,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentColor.withValues(alpha: 0.4),
                            blurRadius: 15,
                            spreadRadius: 1,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        icon: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, size: 20),
                        ),
                        label: const Text(
                          'Add City',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/locations');
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Menu Options with glass cards
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColor.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.primaryColor.withValues(alpha: 0.2),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildMenuOption(
                            context,
                            Icons.share_rounded,
                            'Share your weather',
                            () => _shareWeather(context, selectedCity, weather),
                          ),
                          _buildDivider(),
                          _buildMenuOption(
                            context,
                            Icons.settings_rounded,
                            'Settings',
                            () => Navigator.pushNamed(context, '/settings'),
                          ),
                          _buildDivider(),
                          _buildMenuOption(
                            context,
                            Icons.star_rounded,
                            'Rate me',
                            () => _rateApp(context),
                          ),
                          _buildDivider(),
                          _buildMenuOption(
                            context,
                            Icons.info_outline_rounded,
                            'Version',
                            () => _showAboutDialog(context),
                            subtitle: '1.0.0',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getWeatherIcon(String iconCode, double size, [bool isSelected = false]) {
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
    
    // Override color for selected items
    if (isSelected) {
      iconColor = Colors.white;
    }
    
    return Icon(
      iconData, 
      color: iconColor, 
      size: size,
      shadows: [
        Shadow(
          color: iconColor.withValues(alpha: 0.5),
          blurRadius: 8,
        ),
      ],
    );
  }
  
  Widget _buildMenuOption(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor.withValues(alpha: 0.15),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppTheme.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 13,
                          letterSpacing: 0.2,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppTheme.textSecondaryColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppTheme.primaryColor.withValues(alpha: 0.3),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  void _shareWeather(BuildContext context, city, weather) {
    if (weather != null) {
      final message =
          'Weather in ${city.name}: ${weather.temp.round()}°C, ${weather.description}. Powered by WeatherPulse Weather App!';
      Share.share(message);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weather data not available'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252541),
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Settings will be available in future updates.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFF4A90E2))),
          ),
        ],
      ),
    );
  }

  void _rateApp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252541),
        title: const Text(
          'Rate WeatherPulse',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Thank you for using WeatherPulse! Please rate us on the app store.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // In a real app, you would launch the app store
            },
            child: const Text(
              'Rate Now',
              style: TextStyle(color: Color(0xFF4A90E2)),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252541),
        title: const Text(
          'About WeatherPulse',
          style: TextStyle(color: Colors.white),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WeatherPulse Weather App\nVersion 1.0.0\n\nA futuristic weather app with stunning UI and real-time data.',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 10),
            Text(
              'Powered by OpenWeatherMap API',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFF4A90E2))),
          ),
        ],
      ),
    );
  }
}
