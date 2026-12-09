package com.example.weatherapp.ui.forecast

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.weatherapp.model.ForecastDayUi
import com.example.weatherapp.ui.ErrorView
import com.example.weatherapp.ui.LoadingView

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ForecastScreen(
    city: String,
    onBackClick: () -> Unit,
    viewModel: ForecastViewModel = viewModel()
) {
    // Load once when the screen is first shown
    LaunchedEffect(Unit) {
        if (viewModel.forecast.isEmpty()) viewModel.loadForecast()
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Weather Forecast") },
                navigationIcon = {
                    IconButton(onClick = onBackClick) { Text("←") }
                }
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
        ) {
            // City comes from the navigation parameter
            Text(
                text = city,
                style = MaterialTheme.typography.headlineMedium,
                modifier = Modifier.padding(16.dp)
            )
            when {
                viewModel.isLoading -> LoadingView()
                viewModel.errorMessage != null -> ErrorView(
                    message = viewModel.errorMessage!!,
                    onRetry = { viewModel.loadForecast() }
                )
                else -> ForecastList(
                    forecast = viewModel.forecast,
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@Composable
fun ForecastList(forecast: List<ForecastDayUi>, modifier: Modifier = Modifier) {
    LazyColumn(
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        items(items = forecast, key = { item -> item.date }) { item ->
            ForecastCard(item = item)
        }
    }
}

@Composable
fun ForecastCard(item: ForecastDayUi) {
    Card(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Image(
                painter = painterResource(id = item.iconResource),
                contentDescription = item.description,
                modifier = Modifier.size(56.dp)
            )
            Column(
                modifier = Modifier
                    .weight(1f)
                    .padding(horizontal = 16.dp)
            ) {
                Text(text = item.date, style = MaterialTheme.typography.titleMedium)
                Text(text = item.description)
            }
            Text(
                text = "${item.minimumTemperature}° / ${item.maximumTemperature}°",
                style = MaterialTheme.typography.titleMedium
            )
        }
    }
}
