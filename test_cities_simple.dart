import 'lib/data/cities_database.dart';

void main() {
  print('Testing cities database...');
  
  final cities = CitiesDatabase.allCities;
  print('Total cities: ${cities.length}');
  
  // Find Multan
  final multan = cities.where((city) => 
    city.name.toLowerCase().contains('multan')).toList();
  
  print('Cities with "multan": ${multan.length}');
  for (var city in multan) {
    print('  - ${city.name}, ${city.country}');
  }
  
  // Test search logic  
  final query = 'multan';
  final results = cities.where((city) => 
    city.name.toLowerCase().startsWith(query.toLowerCase())).toList();
  
  print('Search results for "$query": ${results.length}');
  for (var city in results) {
    print('  - ${city.name}, ${city.country}');
  }
}
