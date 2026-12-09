package com.example.weatherapp.ui.forecast

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.weatherapp.BuildConfig
import com.example.weatherapp.model.ForecastDayUi
import com.example.weatherapp.model.toDailyUi
import com.example.weatherapp.network.RetrofitInstance
import kotlinx.coroutines.launch

class ForecastViewModel : ViewModel() {

    var forecast by mutableStateOf<List<ForecastDayUi>>(emptyList())
        private set

    var isLoading by mutableStateOf(false)
        private set

    var errorMessage by mutableStateOf<String?>(null)
        private set

    fun loadForecast() {
        viewModelScope.launch {
            isLoading = true
            errorMessage = null
            try {
                val response = RetrofitInstance.weatherApi.getForecast(
                    latitude = 61.4978,
                    longitude = 23.7610,
                    apiKey = BuildConfig.OPEN_WEATHER_API_KEY
                )
                forecast = response.toDailyUi()
            } catch (e: Exception) {
                errorMessage = e.message ?: "Loading failed"
            } finally {
                isLoading = false
            }
        }
    }
}
