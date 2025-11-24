import 'package:flutter/material.dart';
import 'services/weather.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clima',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoadingScreen(),
    );
  }
}

// Weather Model
class WeatherModel {
  String getWeatherIcon(int condition) {
    if (condition < 300) return '🌩';
    if (condition < 400) return '🌧';
    if (condition < 600) return '☔️';
    if (condition < 700) return '☃️';
    if (condition < 800) return '🌫';
    if (condition == 800) return '☀️';
    if (condition <= 804) return '☁️';
    return '🤷‍';
  }

  String getMessage(int temp) {
    if (temp > 25) return 'It\'s 🍦 time';
    if (temp > 20) return 'Time for shorts and 👕';
    if (temp < 10) return 'You\'ll need 🧣 and 🧤';
    return 'Bring a 🧥 just in case';
  }
}

// Loading Screen
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  final WeatherService weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    getLocationData();
  }

  void getLocationData() async {
    var weatherData = await weatherService.getWeatherByLocation();

    if (mounted && weatherData != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LocationScreen(weatherData: weatherData),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }
}

// Location Screen
class LocationScreen extends StatefulWidget {
  final Map<String, dynamic> weatherData;
  const LocationScreen({super.key, required this.weatherData});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  late int temperature;
  late String weatherIcon;
  late String cityName;
  late String weatherMessage;
  final WeatherModel weather = WeatherModel();

  @override
  void initState() {
    super.initState();
    updateUI(widget.weatherData);
  }

  void updateUI(Map<String, dynamic> weatherData) {
    setState(() {
      double temp = weatherData['main']['temp'];
      temperature = temp.toInt();
      var condition = weatherData['weather'][0]['id'];
      weatherIcon = weather.getWeatherIcon(condition);
      weatherMessage = weather.getMessage(temperature);
      cityName = weatherData['name'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[900]!, Colors.blue[400]!],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.near_me, size: 50),
                    ),
                    IconButton(
                      onPressed: () async {
                        var typedCity = await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const CityScreen()),
                        );
                        if (typedCity != null) {
                          var data = await WeatherService()
                              .getWeatherByCity(typedCity);
                          if (data != null) updateUI(data);
                        }
                      },
                      icon: const Icon(Icons.location_city, size: 50),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text('$temperature°', style: const TextStyle(fontSize: 80)),
                  Text(weatherIcon, style: const TextStyle(fontSize: 80)),
                  Text('$weatherMessage in $cityName',
                      style: const TextStyle(fontSize: 30)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// City Screen
class CityScreen extends StatefulWidget {
  const CityScreen({super.key});

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> {
  late String cityName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 50),
              onPressed: () => Navigator.pop(context),
            ),
            TextField(
              decoration: const InputDecoration(
                  hintText: 'Enter City Name', filled: true),
              onChanged: (value) => cityName = value,
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, cityName),
              child: const Text('Get Weather'),
            ),
          ],
        ),
      ),
    );
  }
}
