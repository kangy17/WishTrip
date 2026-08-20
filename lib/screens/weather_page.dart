import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../themes/rainbow_theme.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();
  Map<String, dynamic>? _weatherData;
  bool _loading = false;

  Future<void> _fetchWeather(String city) async {
    setState(() => _loading = true);

    const apiKey = 'b071ae81ff0d1682b08272d81620f3d9';
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=ru',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => _weatherData = data);
      } else {
        setState(() => _weatherData = {'error': 'Город не найден 😐'});
      }
    } catch (e) {
      setState(() => _weatherData = {'error': 'Проблемы с сетью или API 🤡'});
    } finally {
      setState(() => _loading = false);
    }
  }

  String _getWeatherIcon(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'snow':
        return '❄️';
      case 'thunderstorm':
        return '⛈️';
      default:
        return '🌡️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRainbow = Theme.of(context).primaryColor == RainbowTheme.red ||
        Theme.of(context).colorScheme.primary == RainbowTheme.red;

    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      body: Container(
        decoration: isRainbow
            ? const BoxDecoration(
                  color: RainbowTheme.yellow,
              )
            : BoxDecoration(
                color: isDark ? Colors.black : Colors.white,
              ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Поиск города
            Container(
              decoration: BoxDecoration(
                gradient: isRainbow
                    ? const LinearGradient(
                        colors: [RainbowTheme.red, RainbowTheme.orange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _cityController,
                style: TextStyle(color: isRainbow ? Colors.white : textColor),
                decoration: InputDecoration(
                  hintText: 'Введите город',
                  hintStyle: TextStyle(
                      color:
                          isRainbow ? Colors.white.withOpacity(0.7) : textColor.withOpacity(0.5)),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search, color: isRainbow ? Colors.white : textColor),
                    onPressed: () {
                      final city = _cityController.text.trim();
                      if (city.isNotEmpty) _fetchWeather(city);
                    },
                  ),
                  filled: !isRainbow,
                  fillColor: isRainbow ? Colors.transparent : (isDark ? Colors.grey[800] : Colors.grey[200]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) _fetchWeather(value.trim());
                },
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _weatherData == null
                      ? Center(
                          child: Text(
                            'Введите город, чтобы узнать погоду',
                            style: TextStyle(fontSize: 18, color: textColor),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _weatherData!['error'] != null
                          ? Center(
                              child: Text(
                                _weatherData!['error'],
                                style: TextStyle(fontSize: 18, color: textColor),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _weatherData!['name'],
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _getWeatherIcon(_weatherData!['weather'][0]['main']),
                                  style: const TextStyle(fontSize: 64),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${_weatherData!['main']['temp'].round()}°C, ощущается как ${_weatherData!['main']['feels_like'].round()}°C',
                                  style: TextStyle(fontSize: 20, color: textColor),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Влажность: ${_weatherData!['main']['humidity']}%',
                                  style:
                                      TextStyle(fontSize: 18, color: textColor.withOpacity(0.7)),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _weatherData!['weather'][0]['description'],
                                  style:
                                      TextStyle(fontSize: 18, color: textColor.withOpacity(0.7)),
                                ),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
