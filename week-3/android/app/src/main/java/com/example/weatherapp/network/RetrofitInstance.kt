package com.example.weatherapp.network

import kotlinx.serialization.json.Json
import okhttp3.MediaType.Companion.toMediaType
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory

// One shared Retrofit service for both ViewModels
object RetrofitInstance {
    private const val BASE_URL = "https://api.openweathermap.org/"

    private val json = Json { ignoreUnknownKeys = true }

    val weatherApi: WeatherApiService by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .addConverterFactory(json.asConverterFactory("application/json".toMediaType()))
            .build()
            .create(WeatherApiService::class.java)
    }
}
