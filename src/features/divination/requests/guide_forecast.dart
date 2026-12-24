import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jovian_destiny/jovian_destiny.dart' show BirthPlace;

enum GuidePeriod { sunrise, day, dusk, afterglow, night }

GuidePeriod _periodFrom(Map<String, dynamic> current, Object? daily) {
  // All three timestamps are wall times in the selected city's time zone.
  DateTime? parse(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
  DateTime? event(String key) {
    final times = daily is Map ? daily[key] : null;
    return times is List && times.isNotEmpty ? parse(times.first) : null;
  }

  final now = parse(current['time']);
  final rise = event('sunrise'), set = event('sunset');
  if (now != null && rise != null && set != null && rise.isBefore(set)) {
    final morning = now.difference(rise).inMinutes;
    final evening = now.difference(set).inMinutes;
    if (morning >= -30 && morning < 45) return GuidePeriod.sunrise;
    if (evening >= -55 && evening < 0) return GuidePeriod.dusk;
    if (evening >= 0 && evening < 45) return GuidePeriod.afterglow;
    return morning < 0 || evening >= 0 ? GuidePeriod.night : GuidePeriod.day;
  }
  return current['is_day'] == 0 ? GuidePeriod.night : GuidePeriod.day;
}

enum GuideSky {
  sun,
  overcast,
  rain,
  storm,
  snow,
  clouds,
  moon;

  GuideSky at(GuidePeriod period) {
    if (this != sun && this != moon) return this;
    return period == GuidePeriod.night ? moon : sun;
  }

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
    GuidePeriod? period,
  }) : period =
           period ??
           (sky == GuideSky.moon ? GuidePeriod.night : GuidePeriod.day);

  final GuidePeriod period;

  final GuideSky sky;
  final String label;
  final int temperature;
  final Duration utcOffset;
  final bool windy;

  factory GuideForecast.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final period = _periodFrom(current, json['daily']);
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
      0 || 1 => (GuideSky.sun.at(period), '晴'),
      _ => throw const FormatException('Unknown weather code'),
    };
    return GuideForecast(
      sky,
      label,
      (current['temperature_2m'] as num).round(),
      Duration(seconds: json['utc_offset_seconds'] as int),
      period: period,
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
    'daily': 'sunrise,sunset',
    'forecast_days': '1',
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
