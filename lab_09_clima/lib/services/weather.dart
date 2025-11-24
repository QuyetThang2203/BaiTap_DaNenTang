import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';

class WeatherService {
  final String apiKey = 'YOUR_API_KEY_HERE';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  // Lấy weather theo location
  Future<dynamic> getWeatherByLocation() async {
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    var url = Uri.parse(
        '$baseUrl?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // Lấy weather theo tên thành phố
  Future<dynamic> getWeatherByCity(String cityName) async {
    var url = Uri.parse('$baseUrl?q=$cityName&appid=$apiKey&units=metric');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
