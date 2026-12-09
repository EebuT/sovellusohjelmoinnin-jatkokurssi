package com.example.weatherapp.model

import com.example.weatherapp.R
import java.time.LocalDate
import java.time.format.TextStyle
import java.util.Locale
import kotlin.math.roundToInt

// UI models follow what the screens need, not the JSON

data class CurrentWeatherUi(
    val city: String,
    val temperature: Int,
    val feelsLike: Int,
    val description: String,
    val humidity: Int,
    val windSpeed: Double,
    val iconResource: Int
)

data class ForecastDayUi(
    val date: String,
    val minimumTemperature: Int,
    val maximumTemperature: Int,
    val description: String,
    val iconResource: Int
)

fun iconFor(main: String?): Int = when (main) {
    "Clear" -> R.drawable.weather_clear
    "Clouds" -> R.drawable.weather_cloudy
    "Rain", "Drizzle", "Thunderstorm" -> R.drawable.weather_rain
    "Snow" -> R.drawable.weather_snow
    else -> R.drawable.weather_unknown
}

// Own change: temperatures are rounded to whole degrees
fun CurrentWeatherResponseDto.toUi() = CurrentWeatherUi(
    city = name,
    temperature = main.temp.roundToInt(),
    feelsLike = main.feelsLike.roundToInt(),
    description = weather.firstOrNull()?.description ?: "-",
    humidity = main.humidity,
    windSpeed = wind.speed,
    iconResource = iconFor(weather.firstOrNull()?.main)
)

// The forecast API returns 3-hour steps; group them into days
fun ForecastResponseDto.toDailyUi(): List<ForecastDayUi> =
    list.groupBy { it.dtText.substring(0, 10) }
        .map { (date, items) ->
            val midday = items.minBy { kotlin.math.abs(it.dtText.substring(11, 13).toInt() - 12) }
            ForecastDayUi(
                date = LocalDate.parse(date).dayOfWeek
                    .getDisplayName(TextStyle.FULL, Locale.ENGLISH),
                minimumTemperature = items.minOf { it.main.tempMin }.roundToInt(),
                maximumTemperature = items.maxOf { it.main.tempMax }.roundToInt(),
                description = midday.weather.firstOrNull()?.description ?: "-",
                iconResource = iconFor(midday.weather.firstOrNull()?.main)
            )
        }
        .take(5)
