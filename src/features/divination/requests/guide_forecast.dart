import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jovian_destiny/jovian_destiny.dart' show BirthPlace;

enum GuideSky {
  sun,
  overcast,
  rain,
  storm,
  snow,
  clouds,
  moon;

  bool get deepSky => this == overcast || this == storm;
}

const defaultWeatherCity = BirthPlace(
  id: '1796236',
  name: '中国 · 上海市',
  countryCode: 'CN',
  country: '中国',
  region: '上海市',
  city: '上海',
  latitude: 31.222,
  longitude: 121.458,
  timeZone: 'Asia/Shanghai',
);

class GuideForecast {
  const GuideForecast(
    this.sky,
    this.label,
    this.temperature,
    this.utcOffset, {
    this.windy = false,
  });

  final GuideSky sky;
  final String label;
  final int temperature;
  final Duration utcOffset;
  final bool windy;

  factory GuideForecast.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final wind = current['wind_speed_10m'] as num;
    final code = current['weather_code'] as int;
    // Wind drives the animation independently of the WMO sky condition.
    final (sky, label) = switch (code) {
      71 || 73 || 75 || 77 || 85 || 86 => (GuideSky.snow, '下雪'),
      51 || 53 || 55 || 56 || 57 || 61 || 80 => (GuideSky.rain, '小雨'),
      63 || 65 || 66 || 67 || 81 || 82 => (GuideSky.rain, '下雨'),
      95 || 96 || 97 || 99 => (GuideSky.storm, '雷暴'),
      45 || 48 => (GuideSky.overcast, '有雾'),
      3 => (GuideSky.overcast, '阴天'),
      2 => (GuideSky.clouds, '多云'),
      0 || 1 => (current['is_day'] == 0 ? GuideSky.moon : GuideSky.sun, '晴'),
      _ => throw const FormatException('Unknown weather code'),
    };
    return GuideForecast(
      sky,
      label,
      (current['temperature_2m'] as num).round(),
      Duration(seconds: json['utc_offset_seconds'] as int),
      windy: wind >= 20,
    );
  }

  DateTime nextRefresh(DateTime now) {
    final local = now.toUtc().add(utcOffset);
    final midnight = DateTime.utc(
      local.year,
      local.month,
      local.day + 1,
    ).subtract(utcOffset);
    final interval = now.add(const Duration(minutes: 15));
    return midnight.isBefore(interval) ? midnight : interval;
  }
}

Future<GuideForecast> fetchGuideForecast(BirthPlace city) async {
  final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': city.latitude.toStringAsFixed(2),
    'longitude': city.longitude.toStringAsFixed(2),
    'current': 'weather_code,wind_speed_10m,temperature_2m,is_day',
    'timezone': 'auto',
  });
  final client = http.Client();
  try {
    final response = await client.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw http.ClientException('Weather unavailable');
    }
    return GuideForecast.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  } finally {
    client.close();
  }
}
