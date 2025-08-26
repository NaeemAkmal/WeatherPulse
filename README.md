# WeatherPulse ⛈️

A modern, feature-rich Flutter weather application with stunning UI/UX design and comprehensive weather information.

## 🌟 Features

### ✨ Core Features
- **Real-time Weather Data** - Get current weather conditions for any city worldwide
- **7-Day Weather Forecast** - Detailed daily weather predictions
- **Hourly Forecast** - Hour-by-hour weather updates
- **Multi-City Management** - Add up to 7 cities and switch between them
- **Location-based Weather** - Auto-detect current location for weather
- **Search Cities** - Advanced city search with 2000+ cities database

### 🎨 UI/UX Features
- **Modern Glass Morphism Design** - Beautiful glassmorphic interface
- **Dark Theme** - Elegant dark mode optimized for all screens
- **Smooth Animations** - Fluid transitions and micro-interactions
- **Responsive Design** - Works perfectly on all screen sizes
- **Custom Weather Icons** - Beautiful weather condition representations

### 🚀 Advanced Features
- **Offline City Database** - Works without internet for city search
- **Smart City Search** - Search by city name or country
- **Weather Analytics** - Detailed atmospheric conditions
- **Performance Optimized** - Fast loading and smooth scrolling
- **Cross-platform** - Works on Android, iOS, and Web

## 📱 Screenshots

### Home Screen
- Beautiful weather overview with current conditions
- Temperature, feels-like, min/max temperatures
- Weather description and atmospheric data
- Location and date information

### City Management
- Add/remove cities with swipe gestures
- Visual weather indicators for each city
- Quick city switching functionality
- Maximum 7 cities support

### Search Functionality
- Real-time city search with instant results
- Local database with 2000+ cities
- Search by city name or country
- Debounced search for better performance

## 🛠️ Technical Stack

### Framework & Language
- **Flutter 3.x** - Cross-platform mobile development
- **Dart 3.x** - Programming language

### State Management
- **Provider** - Lightweight state management solution
- **ChangeNotifier** - Reactive state updates

### APIs & Services
- **OpenWeatherMap API** - Weather data source
- **Geolocator** - Location services
- **HTTP** - API communication

### Local Data
- **Cities Database** - 2000+ cities with coordinates
- **Provider Pattern** - Local state persistence

### UI/UX Libraries
- **Google Fonts** - Typography
- **Flutter Animate** - Smooth animations
- **Custom Widgets** - Glassmorphic components

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants.dart      # App constants
│   └── theme.dart         # Theme configuration
├── data/
│   └── cities_database.dart # Local cities data
├── models/
│   ├── city.dart          # City model
│   └── weather.dart       # Weather model
├── providers/
│   ├── city_provider.dart     # City management
│   ├── weather_provider.dart  # Weather data
│   └── theme_provider.dart    # Theme management
├── screens/
│   ├── home_screen.dart       # Main weather display
│   ├── location_screen.dart   # City management
│   ├── forecast_screen.dart   # Weather forecast
│   └── settings_screen.dart   # App settings
├── services/
│   └── weather_service.dart   # API integration
├── widgets/
│   ├── search_city_dialog.dart  # City search
│   └── weather_card.dart       # Weather components
└── main.dart              # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Android/iOS device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/weatherpulse.git
   cd weatherpulse
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **API Configuration**
   - Get a free API key from [OpenWeatherMap](https://openweathermap.org/api)
   - Update the API key in `lib/core/constants.dart`

4. **Run the application**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### API Setup
1. Sign up at [OpenWeatherMap](https://openweathermap.org/api)
2. Generate your free API key
3. Add the key to `lib/core/constants.dart`:
   ```dart
   static const String weatherApiKey = 'YOUR_API_KEY_HERE';
   ```

### Permissions
The app requires the following permissions:
- **Location** - For current location weather
- **Internet** - For weather data API calls

## 🎨 Customization

### Theme Customization
Edit `lib/core/theme.dart` to customize:
- Color schemes
- Gradients
- Typography
- Glassmorphism effects

### Adding Cities
Add more cities to `lib/data/cities_database.dart`:
```dart
City(
  name: 'New City',
  country: 'Country',
  lat: latitude,
  lon: longitude,
),
```

## 🧪 Testing

### Run Tests
```bash
flutter test
```

## 🚀 Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📦 Key Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  http: ^1.4.0
  geolocator: ^10.1.1
  intl: ^0.20.2
  google_fonts: ^6.3.0
  flutter_animate: ^4.5.2
  fl_chart: ^0.65.0
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Guidelines
1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style
- Follow Dart/Flutter best practices
- Use meaningful variable names
- Add comments for complex logic
- Follow the existing architecture pattern

## 📄 License

This project is licensed under the MIT License.

## 👨‍💻 Author

**Naeem**
- Project: WeatherPulse Flutter App
- A modern weather application with glassmorphic design

## 🙏 Acknowledgments

- [OpenWeatherMap](https://openweathermap.org/) for weather data API
- [Flutter](https://flutter.dev/) for the amazing framework
- [Material Design](https://material.io/) for design guidelines

## 📞 Support

If you found this project helpful, please give it a ⭐! 

For support or questions, create an issue in this repository.

---

**Built with ❤️ using Flutter**
