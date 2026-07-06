import 'package:dio/dio.dart';

class WeatherData {
  final double temp;
  final String condition;
  final String icon;
  final int humidity;
  final double windSpeed;

  WeatherData({
    required this.temp,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temp: (json['main']['temp'] as num).toDouble(),
      condition: json['weather'][0]['main'] as String,
      icon: json['weather'][0]['icon'] as String,
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
    );
  }
}

class WeatherService {
  static const _apiKey = '6204303246f2a22aace4151fdc045365';
  static final _dio = Dio();

  static Future<WeatherData?> getWeather(double lat, double lon) async {
    try {
      final response = await _dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
        },
      );
      return WeatherData.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }
}
