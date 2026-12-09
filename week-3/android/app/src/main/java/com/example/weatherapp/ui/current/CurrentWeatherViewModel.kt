package com.example.weatherapp.ui.current

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.weatherapp.BuildConfig
import com.example.weatherapp.model.CurrentWeatherUi
import com.example.weatherapp.model.toUi
import com.example.weatherapp.network.RetrofitInstance
import kotlinx.coroutines.launch

class CurrentWeatherViewModel : ViewModel() {

    // null + not loading + no error = initial state
    var weather by mutableStateOf<CurrentWeatherUi?>(null)
        private set

    var isLoading by mutableStateOf(false)
        private set

    var errorMessage by mutableStateOf<String?>(null)
        private set

    fun loadWeather() {
        viewModelScope.launch {
            isLoading = true
            errorMessage = null
            try {
                val response = RetrofitInstance.weatherApi.getWeather(
                    latitude = 61.4978,
                    longitude = 23.7610,
                    apiKey = BuildConfig.OPEN_WEATHER_API_KEY
                )
                weather = response.toUi()
            } catch (e: Exception) {
                errorMessage = e.message ?: "Loading failed"
            } finally {
                isLoading = false
            }
        }
    }
}
