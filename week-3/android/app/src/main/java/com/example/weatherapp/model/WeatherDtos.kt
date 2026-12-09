package com.example.weatherapp.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// DTOs follow the JSON of OpenWeather /data/2.5/weather and /data/2.5/forecast

@Serializable
data class WeatherDescriptionDto(
    val main: String,
    val description: String
)

@Serializable
data class MainDto(
    val temp: Double,
    @SerialName("feels_like") val feelsLike: Double,
    @SerialName("temp_min") val tempMin: Double,
    @SerialName("temp_max") val tempMax: Double,
    val humidity: Int
)

@Serializable
data class WindDto(
    val speed: Double
)

@Serializable
data class CurrentWeatherResponseDto(
    val name: String,
    val dt: Long,
    val main: MainDto,
    val wind: WindDto,
    val weather: List<WeatherDescriptionDto>
)

@Serializable
data class ForecastItemDto(
    val dt: Long,
    @SerialName("dt_txt") val dtText: String,
    val main: MainDto,
    val weather: List<WeatherDescriptionDto>
)

@Serializable
data class ForecastResponseDto(
    val list: List<ForecastItemDto>
)
