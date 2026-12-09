// Data models for the OpenWeather responses. Only the fields the UI needs.

class CurrentWeather {
  const CurrentWeather({
    required this.city,
    required this.country,
    required this.lat,
    required this.lon,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.conditionId,
  });

  final String city;
  final String country;
  final double lat;
  final double lon;
  final double temp;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final int conditionId;

  // JSON from /data/2.5/weather
  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    final coord = json['coord'] as Map<String, dynamic>;
    return CurrentWeather(
      city: json['name'] as String,
      country:
          (json['sys'] as Map<String, dynamic>)['country'] as String? ?? '',
      lat: (coord['lat'] as num).toDouble(),
      lon: (coord['lon'] as num).toDouble(),
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: ((json['wind'] as Map<String, dynamic>)['speed'] as num)
          .toDouble(),
      description: weather['description'] as String,
      conditionId: (weather['id'] as num).toInt(),
    );
  }
}

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.min,
    required this.max,
    required this.description,
    required this.conditionId,
  });

  final DateTime date;
  final double min;
  final double max;
  final String description;
  final int conditionId;

  // /data/2.5/forecast returns 3-hour rows for 5 days. Group them by the
  // city's local date and take min/max per day.
  static List<ForecastDay> listFromJson(Map<String, dynamic> json) {
    final offset = Duration(
      seconds: (json['city'] as Map<String, dynamic>)['timezone'] as int? ?? 0,
    );
    final byDay = <DateTime, List<Map<String, dynamic>>>{};
    for (final row in (json['list'] as List).cast<Map<String, dynamic>>()) {
      final utc = DateTime.fromMillisecondsSinceEpoch(
        (row['dt'] as int) * 1000,
        isUtc: true,
      );
      final local = utc.add(offset);
      final day = DateTime.utc(local.year, local.month, local.day);
      byDay.putIfAbsent(day, () => []).add(row);
    }

    final days = byDay.entries.map((entry) {
      final rows = entry.value;
      final temps = rows
          .map((r) => ((r['main'] as Map)['temp'] as num).toDouble())
          .toList();
      // The middle row of the day describes the day best
      final middle = rows[rows.length ~/ 2];
      final weather = (middle['weather'] as List).first as Map;
      return ForecastDay(
        date: entry.key,
        min: temps.reduce((a, b) => a < b ? a : b),
        max: temps.reduce((a, b) => a > b ? a : b),
        description: weather['description'] as String,
        conditionId: (weather['id'] as num).toInt(),
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    return days.take(5).toList();
  }
}
