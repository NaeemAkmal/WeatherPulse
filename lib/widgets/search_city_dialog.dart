import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:ui';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/city.dart';
import '../data/cities_database.dart';

class SearchCityDialog extends StatefulWidget {
  const SearchCityDialog({super.key});

  @override
  State<SearchCityDialog> createState() => _SearchCityDialogState();
}

class _SearchCityDialogState extends State<SearchCityDialog> {
  final TextEditingController _controller = TextEditingController();
  List<City> _suggestions = [];
  bool _loading = false;
  Timer? _debounceTimer;
  int _searchSeq = 0;
  String _lastSearchQuery = '';

  void _debouncedSearch(String query) {
    print('📱 DEBOUNCED SEARCH called with: "$query"');
    
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    // Avoid duplicate searches
    if (query == _lastSearchQuery) {
      print('⚠️ Same query as last search, skipping');
      return;
    }
    
    _lastSearchQuery = query;
    
    // Use longer debounce for Android to handle IME properly
    _debounceTimer = Timer(Duration(milliseconds: 300), () {
      if (mounted) {
        _searchCities(query);
      }
    });
  }
  
  void _searchCities(String query) {
    print('🔍 ACTUAL SEARCH START: "$query"');
    
    if (query.length < 2) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _loading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _loading = true);
    }

    // ONLY local database - NO API calls ever!
    List<City> localResults = _getFallbackCities(query);

    print('✅ Found ${localResults.length} local results for "$query"');
    for (int i = 0; i < localResults.take(3).length; i++) {
      print('  ${i + 1}. ${localResults[i].name}, ${localResults[i].country}');
    }

    if (mounted) {
      setState(() {
        _suggestions = localResults.take(8).toList();
        _loading = false;
      });
    }
  }
  
  List<City> _getFallbackCities(String query) {
    // Use the comprehensive cities database with 2000+ cities
    final fallbackCities = CitiesDatabase.allCities;
    final queryLower = query.toLowerCase().trim();
    
    List<City> results = [];
    
    // First priority: Exact matches (starts with query)
    for (City city in fallbackCities) {
      if (city.name.toLowerCase().startsWith(queryLower)) {
        results.add(city);
      }
    }
    
    // Second priority: Contains query
    for (City city in fallbackCities) {
      if (!city.name.toLowerCase().startsWith(queryLower) && 
          city.name.toLowerCase().contains(queryLower)) {
        results.add(city);
      }
    }
    
    // Third priority: Country matches
    for (City city in fallbackCities) {
      if (!city.name.toLowerCase().contains(queryLower) && 
          city.country.toLowerCase().contains(queryLower)) {
        results.add(city);
      }
    }
    
    // Remove duplicates and limit to 8 results
    Set<String> seen = {};
    List<City> uniqueResults = [];
    
    for (City city in results) {
      String key = '${city.name.toLowerCase()}-${city.country.toLowerCase()}';
      if (!seen.contains(key) && uniqueResults.length < 8) {
        seen.add(key);
        uniqueResults.add(city);
      }
    }
    
    return uniqueResults;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 SearchCityDialog build() called');
    
    return Dialog(
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 400,
        ),
        padding: EdgeInsets.all(24),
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
                        hintText: 'Search cities worldwide...',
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
                        print('📱 TextField onChanged: "$value"');
                        print('📱 Controller text: "${_controller.text}"');
                        
                        // Update UI immediately to show clear button
                        setState(() {});
                        
                        // Use debounced search for Android IME compatibility
                        _debouncedSearch(value.trim());
                      },
                      onSubmitted: (value) {
                        print('📱 onSubmitted: "$value"');
                        _searchCities(value.trim());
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
                  
                  if (!_loading && _suggestions.isEmpty && _controller.text.length >= 2)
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
                                    Icons.place_rounded,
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
    );
  }
}
