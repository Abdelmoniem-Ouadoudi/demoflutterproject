import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme.dart';

// OpenWeatherMap key (name: ISGA_IDWM)
const apiKey = '445753bad04b23a0158ac141500afac3';

class Weather extends StatefulWidget {
  const Weather({super.key});

  @override
  State<Weather> createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  final _city = TextEditingController();
  dynamic _weatherData;
  String _error = '';

  Future<void> _getWeatherData() async {
    final city = _city.text.trim();
    if (city.isEmpty) {
      setState(() => _error = 'Type a city name');
      return;
    }
    dynamic data;
    var error = '';
    try {
      // Uri.https also handles spaces and accents in the city name.
      final response = await http.get(
        Uri.https('api.openweathermap.org', '/data/2.5/weather', {
          'q': city,
          'appid': apiKey,
          'units': 'metric',
        }),
      );
      final json = jsonDecode(response.body);
      if (response.statusCode == 200) {
        data = json;
      } else {
        error = json['message']; // for example: city not found
      }
    } catch (e) {
      error = 'Connection problem';
    }
    if (!mounted) return; // the page was closed while waiting
    setState(() {
      _weatherData = data;
      _error = error;
    });
  }

  Widget _stat(String label, Object? value) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: AppTheme.radius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text('$value',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = _weatherData;
    var country = data?['sys']['country'];
    if (country == 'EH') country = 'MA';
    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          TextField(
            controller: _city,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _getWeatherData(),
            decoration: InputDecoration(
              labelText: 'City name',
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                tooltip: 'Get the weather',
                onPressed: _getWeatherData,
              ),
            ),
          ),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: theme.colorScheme.error)),
            ),
          if (data != null) ...[
            const SizedBox(height: 48),
            Row(
              children: [
                Text('${data['name'] ?? _city.text.trim()}',
                    style: theme.textTheme.titleLarge),
                const SizedBox(width: 12),
                Image.network(
                  'https://flagsapi.com/$country/flat/32.png',
                  height: 24,
                  fit: BoxFit.contain,
                  // No flag for this country: show nothing.
                  errorBuilder: (context, error, stack) => const SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${data['main']['temp']}°',
                style: theme.textTheme.displayMedium
                    ?.copyWith(color: theme.colorScheme.primary)),
            const SizedBox(height: 32),
            Row(
              children: [
                _stat('Pressure', '${data['main']['pressure']} hPa'),
                const SizedBox(width: 8),
                _stat('Humidity', '${data['main']['humidity']} %'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
