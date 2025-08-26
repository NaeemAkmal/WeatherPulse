// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../models/city.dart';
import '../core/theme.dart';
import '../widgets/search_city_dialog.dart';
import '../widgets/simple_test_dialog.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var cityProvider = Provider.of<CityProvider>(context);
    var weatherProvider = Provider.of<WeatherProvider>(context);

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
                      child: Text(
                        'Location Management',
                        style: TextStyle(
                          color: AppTheme.textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.secondaryColor.withOpacity(0.2),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.menu_rounded,
                          color: AppTheme.secondaryColor,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/menu'),
                      ),
                    ),
                  ],
                ),
              ),

              // Cities List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  itemCount: cityProvider.cities.length,
                  itemBuilder: (context, index) {
                    City city = cityProvider.cities[index];
                    var weather = weatherProvider.getWeather(city);
                    bool isSelected = cityProvider.isCitySelected(city);

                    return Dismissible(
                      key: Key('${city.name}-${city.country}'),
                      direction: cityProvider.cities.length > 1
                          ? DismissDirection.endToStart
                          : DismissDirection.none,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red.withOpacity(0.8), Colors.red],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.only(right: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.delete_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        if (cityProvider.cities.length <= 1) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Cannot delete the last city!'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return false;
                        }

                        return await showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              backgroundColor: AppTheme.cardColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              title: Text(
                                'Delete City',
                                style: TextStyle(
                                  color: AppTheme.textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              content: Text(
                                'Are you sure you want to remove ${city.name} from your list?',
                                style: TextStyle(
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      color: AppTheme.textSecondaryColor,
                                    ),
                                  ),
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.red.withOpacity(0.8),
                                        Colors.red,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextButton(
                                    child: Text(
                                      'Delete',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      onDismissed: (direction) {
                        cityProvider.removeCity(city);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${city.name} removed from your list',
                            ),
                            backgroundColor: AppTheme.primaryColor,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? AppTheme.gradientPrimary
                              : null,
                          color: isSelected
                              ? null
                              : AppTheme.cardColor.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : AppTheme.primaryColor.withOpacity(0.3),
                            width: 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 15,
                                    spreadRadius: 1,
                                    offset: Offset(0, 5),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              cityProvider.selectCity(city);
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  // City Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              city.name,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppTheme.textColor,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.location_on_rounded,
                                              color: isSelected
                                                  ? Colors.white.withOpacity(
                                                      0.8,
                                                    )
                                                  : AppTheme.primaryColor,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          city.country,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white.withOpacity(0.7)
                                                : AppTheme.textSecondaryColor,
                                            fontSize: 14,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        if (isSelected)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6,
                                            ),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.2,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                'Selected',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  // Weather Info
                                  Column(
                                    children: [
                                      if (weather != null) ...[
                                        Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isSelected
                                                ? Colors.white.withOpacity(0.2)
                                                : AppTheme.primaryColor
                                                      .withOpacity(0.1),
                                          ),
                                          child: _getWeatherIcon(weather.icon),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${weather.temp.round()}°',
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.textColor,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ] else
                                        CircularProgressIndicator(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.primaryColor,
                                          strokeWidth: 2,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Add City Button
              Container(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.gradientSecondary,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentColor.withOpacity(0.4),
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
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_rounded, size: 20),
                    ),
                    label: const Text(
                      'Add New City',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    onPressed: () async {
                      print('📱 Add City button pressed');
                      
                      // Check if we can add more cities
                      if (!cityProvider.canAddMoreCities()) {
                        print('⚠️ Maximum cities reached');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Maximum 7 cities allowed! Remove a city first.',
                            ),
                            backgroundColor: Colors.orange,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                        return;
                      }

                      print('🔍 Attempting to show SearchCityDialog...');
                      try {
                        City? newCity = await showDialog<City?>(
                          context: context,
                          barrierDismissible: true,
                          builder: (BuildContext dialogContext) {
                            print('⚙️ Dialog builder called');
                            return const SimpleTestDialog();
                          },
                        );
                        print('✅ Dialog closed with result: $newCity');
                        
                        if (newCity != null) {
                          print('🎆 New city selected: ${newCity.name}');
                        } else {
                          print('❌ Dialog was cancelled or returned null');
                        }

                        if (newCity != null && mounted) {
                        // Check if city already exists
                        bool cityExists = cityProvider.cities.any(
                          (c) =>
                              c.name.toLowerCase() ==
                                  newCity.name.toLowerCase() &&
                              c.country.toLowerCase() ==
                                  newCity.country.toLowerCase(),
                        );

                        if (cityExists) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${newCity.name} already exists in your list!',
                              ),
                              backgroundColor: Colors.orange,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }

                        cityProvider.addCity(newCity);

                        // Fetch weather for new city immediately
                        try {
                          await weatherProvider.fetchWeatherForCity(newCity);
                          print(
                            'Weather fetched successfully for ${newCity.name}',
                          );
                        } catch (e) {
                          print('Error fetching weather for new city: $e');
                        }

                        // Show confirmation with remaining slots info
                        if (mounted) {
                          final remaining = cityProvider.remainingSlots;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${newCity.name} added successfully! ${remaining > 0 ? "$remaining slots remaining" : "List full"}',
                              ),
                              backgroundColor: AppTheme.primaryColor,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      }
                      } catch (e) {
                        print('❌ Error showing dialog: $e');
                      }
                    },
                  ),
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
      size: 24,
      shadows: [Shadow(color: iconColor.withOpacity(0.5), blurRadius: 8)],
    );
  }
}
