import 'lib/data/cities_database.dart';
import 'lib/models/city.dart';

void main() {
  print('Testing city search for "wash"...\n');
  
  final query = 'wash';
  final queryLower = query.toLowerCase().trim();
  final allCities = CitiesDatabase.allCities;
  
  print('Total cities in database: ${allCities.length}');
  
  // Check if there are cities that actually start with "Wash"
  var washStartCities = allCities.where((city) => 
    city.name.toLowerCase().startsWith('wash')).toList();
  
  print('\nCities starting with "wash":');
  for (var city in washStartCities) {
    print('  ${city.name}, ${city.country}');
  }
  
  // Check if Washington is in the database
  var washingtonCities = allCities.where((city) => 
    city.name.toLowerCase().contains('washington')).toList();
  
  print('\nCities containing "washington":');
  for (var city in washingtonCities) {
    print('  ${city.name}, ${city.country}');
  }
  
  // Check for any cities that might be showing up as "Wash GB" or "Wash SY"
  var suspiciousCities = allCities.where((city) => 
    city.name.toLowerCase() == 'wash').toList();
  
  print('\nCities with exact name "wash":');
  for (var city in suspiciousCities) {
    print('  ${city.name}, ${city.country}');
  }
  
  // Complete search logic test
  List<City> results = [];
  
  // First priority: Exact matches (starts with query)
  for (City city in allCities) {
    if (city.name.toLowerCase().startsWith(queryLower)) {
      results.add(city);
    }
  }
  
  // Second priority: Contains query
  List<City> containsResults = [];
  for (City city in allCities) {
    if (!city.name.toLowerCase().startsWith(queryLower) && 
        city.name.toLowerCase().contains(queryLower)) {
      containsResults.add(city);
    }
  }
  
  // Final combined results
  List<City> finalResults = [...results, ...containsResults];
  
  // Remove duplicates and limit to 8 results
  Set<String> seen = {};
  List<City> uniqueResults = [];
  
  for (City city in finalResults) {
    String key = '${city.name.toLowerCase()}-${city.country.toLowerCase()}';
    if (!seen.contains(key) && uniqueResults.length < 8) {
      seen.add(key);
      uniqueResults.add(city);
    }
  }
  
  print('\nFinal search results for "$query" (exactly what app should show):');
  for (int i = 0; i < uniqueResults.length; i++) {
    print('  ${i+1}. ${uniqueResults[i].name}, ${uniqueResults[i].country}');
  }
}
