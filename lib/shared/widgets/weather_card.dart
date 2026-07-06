import 'package:flutter/material.dart';
import 'package:weather_icons/weather_icons.dart';
import '../services/weather_service.dart';

class WeatherCard extends StatefulWidget {
  final double lat;
  final double lon;

  const WeatherCard({super.key, required this.lat, required this.lon});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  WeatherData? _weather;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await WeatherService.getWeather(widget.lat, widget.lon);
    if (mounted)
      setState(() {
        _weather = data;
        _loading = false;
      });
  }

  IconData _weatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return WeatherIcons.day_sunny;
      case 'clouds':
        return WeatherIcons.cloudy;
      case 'rain':
        return WeatherIcons.rain;
      case 'drizzle':
        return WeatherIcons.sprinkle;
      case 'thunderstorm':
        return WeatherIcons.thunderstorm;
      case 'snow':
        return WeatherIcons.snow;
      case 'mist':
      case 'fog':
      case 'haze':
        return WeatherIcons.fog;
      default:
        return WeatherIcons.day_cloudy;
    }
  }

  Color _weatherColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return const Color(0xFFFFA726);
      case 'rain':
      case 'drizzle':
        return const Color(0xFF42A5F5);
      case 'thunderstorm':
        return const Color(0xFF7E57C2);
      case 'snow':
        return const Color(0xFF90CAF9);
      case 'clouds':
        return const Color(0xFF78909C);
      default:
        return const Color(0xFF78909C);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        height: 80,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.black,
            ),
          ),
        ),
      );
    }

    if (_weather == null) return const SizedBox.shrink();

    final color = _weatherColor(_weather!.condition);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Icon cuaca
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: BoxedIcon(
                _weatherIcon(_weather!.condition),
                size: 28,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Suhu & kondisi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_weather!.temp.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  _weather!.condition,
                  style: TextStyle(
                    fontSize: 13,
                    color: color.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Humidity & wind
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  BoxedIcon(
                    WeatherIcons.humidity,
                    size: 18,
                    color: Colors.grey[600]!,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_weather!.humidity}%',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  BoxedIcon(
                    WeatherIcons.wind,
                    size: 20,
                    color: Colors.grey[600]!,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_weather!.windSpeed.toStringAsFixed(1)} m/s',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
