import 'package:flutter/material.dart';

// Temperature text in °C or °F. The API always returns Celsius.
String formatTemp(double celsius, bool useFahrenheit) {
  if (useFahrenheit) {
    return '${(celsius * 9 / 5 + 32).round()} °F';
  }
  return '${celsius.round()} °C';
}

// OpenWeather condition id -> Material icon
// https://openweathermap.org/weather-conditions
IconData iconFor(int conditionId) {
  if (conditionId >= 200 && conditionId < 300) return Icons.thunderstorm;
  if (conditionId >= 300 && conditionId < 600) return Icons.umbrella;
  if (conditionId >= 600 && conditionId < 700) return Icons.ac_unit;
  if (conditionId >= 700 && conditionId < 800) return Icons.foggy;
  if (conditionId == 800) return Icons.wb_sunny;
  return Icons.cloud;
}

String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
