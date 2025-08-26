// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:ui';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/city.dart';

class SearchCityDialog extends StatefulWidget {
  const SearchCityDialog({super.key});

  @override
  State<SearchCityDialog> createState() => _SearchCityDialogState();
}

class _SearchCityDialogState extends State<SearchCityDialog> {
  final TextEditingController _controller = TextEditingController();
  List<City> _suggestions = [];
  bool _loading = false;

  Future<void> _searchCities(String query) async {
    if (query.length < 2) {
      setState(() => _suggestions = []);
      return;
    }

    setState(() {
      _loading = true;
      _suggestions = [];
    });

    try {
      // Clean the query
      final cleanQuery = Uri.encodeQueryComponent(query.trim());
      final url =
          'https://api.openweathermap.org/geo/1.0/direct?q=$cleanQuery&limit=8&appid=$apiKey';

      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'User-Agent': 'SkyCast Weather App',
            },
          )
          .timeout(Duration(seconds: 15));

      if (response.statusCode == 200) {
        final String body = response.body;
        if (body.isNotEmpty) {
          final list = jsonDecode(body) as List;

          if (mounted) {
            setState(() {
              _suggestions = list
                  .where((e) => e['name'] != null && e['country'] != null)
                  .map(
                    (e) => City(
                      name: e['name'].toString(),
                      country: e['country'].toString(),
                      lat: (e['lat'] is num) ? e['lat'].toDouble() : 0.0,
                      lon: (e['lon'] is num) ? e['lon'].toDouble() : 0.0,
                    ),
                  )
                  .where(
                    (city) => city.name.isNotEmpty && city.country.isNotEmpty,
                  )
                  .toList();
              _loading = false;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _suggestions = [];
              _loading = false;
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _suggestions = [];
            _loading = false;
          });
        }
      }
    } catch (e) {
      // Check if it's a CORS or network error
      if (e.toString().contains('Failed to fetch') ||
          e.toString().contains('CORS')) {
        // Fallback: Use predefined popular cities if CORS error
        if (mounted) {
          setState(() {
            _suggestions = _getFallbackCities(query);
            _loading = false;
          });
          return;
        }
      }

      if (mounted) {
        setState(() {
          _suggestions = [];
          _loading = false;
        });
      }
    }
  }

  List<City> _getFallbackCities(String query) {
    // Fallback list of Pakistani cities when API fails
    final fallbackCities = [
      City(name: 'Multan', country: 'Pakistan', lat: 30.1956, lon: 71.4757),
      City(name: 'Karachi', country: 'Pakistan', lat: 24.8607, lon: 67.0011),
      City(name: 'Faisalabad', country: 'Pakistan', lat: 31.4504, lon: 73.1350),
      City(name: 'Rawalpindi', country: 'Pakistan', lat: 33.5651, lon: 73.0169),
      City(name: 'Sialkot', country: 'Pakistan', lat: 32.4945, lon: 74.5229),
      City(name: 'Quetta', country: 'Pakistan', lat: 30.1798, lon: 66.9750),
      City(name: 'Peshawar', country: 'Pakistan', lat: 34.0151, lon: 71.5249),
      City(name: 'Gujranwala', country: 'Pakistan', lat: 32.1877, lon: 74.1945),
      City(name: 'Hyderabad', country: 'Pakistan', lat: 25.3924, lon: 68.3737),
      City(name: 'Sargodha', country: 'Pakistan', lat: 32.0836, lon: 72.6711),
    ];

    // Filter based on query
    return fallbackCities
        .where((city) => city.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 450,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor.withOpacity(0.95),
              AppTheme.surfaceColor.withOpacity(0.95),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
              offset: Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.gradientPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.search_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Find Your City',
                          style: TextStyle(
                            color: AppTheme.textColor,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.textSecondaryColor.withOpacity(0.2),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppTheme.textSecondaryColor,
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Search Input
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.white.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      style: TextStyle(
                        color: AppTheme.textColor,
                        fontSize: 16,
                        letterSpacing: 0.3,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search Pakistani cities...',
                        hintStyle: TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 16,
                        ),
                        prefixIcon: Container(
                          margin: EdgeInsets.all(12),
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.gradientPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        suffixIcon: _controller.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear_rounded,
                                  color: AppTheme.textSecondaryColor,
                                  size: 20,
                                ),
                                onPressed: () {
                                  _controller.clear();
                                  setState(() {
                                    _suggestions = [];
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        _searchCities(value);
                      },
                    ),
                  ),

                  SizedBox(height: 20),

                  // Loading/Results
                  if (_loading)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryColor,
                          strokeWidth: 3,
                        ),
                      ),
                    ),

                  if (!_loading &&
                      _suggestions.isEmpty &&
                      _controller.text.length >= 2)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No results found. Try different spelling.',
                          style: TextStyle(
                            color: AppTheme.textSecondaryColor,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  if (_suggestions.isNotEmpty)
                    Flexible(
                      child: Container(
                        constraints: BoxConstraints(maxHeight: 250),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _suggestions.length,
                          itemBuilder: (ctx, i) {
                            final city = _suggestions[i];
                            return Container(
                              margin: EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.1),
                                    Colors.white.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.primaryColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.gradientAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.location_city_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                                title: Text(
                                  city.name,
                                  style: TextStyle(
                                    color: AppTheme.textColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  city.country,
                                  style: TextStyle(
                                    color: AppTheme.textSecondaryColor,
                                    fontSize: 12,
                                  ),
                                ),
                                onTap: () => Navigator.pop(context, city),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
