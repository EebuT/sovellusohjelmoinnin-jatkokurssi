package com.example.locationapp.ui

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.core.content.ContextCompat
import com.example.locationapp.data.LastLocationStore
import com.google.android.gms.location.LocationServices
import com.google.android.gms.location.Priority
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import java.time.LocalTime
import java.time.format.DateTimeFormatter

data class LocationResult(
    val latitude: Double,
    val longitude: Double,
    val accuracy: Float,
    val time: String
)

private fun hasLocationPermission(context: Context): Boolean =
    ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) ==
        PackageManager.PERMISSION_GRANTED

@Composable
fun LocationCard() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val store = remember { LastLocationStore(context) }
    val fusedClient = remember { LocationServices.getFusedLocationProviderClient(context) }

    var location by remember { mutableStateOf<LocationResult?>(null) }
    var message by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(false) }

    // Value restored from DataStore (also after an app restart)
    val savedLocation by store.lastLocation.collectAsState(initial = null)

    @SuppressLint("MissingPermission") // only called after the permission check
    fun fetchLocation() {
        scope.launch {
            isLoading = true
            message = null
            try {
                val result = fusedClient
                    .getCurrentLocation(Priority.PRIORITY_BALANCED_POWER_ACCURACY, null)
                    .await()
                if (result == null) {
                    message = "Sijaintia ei saatu. Onko sijaintipalvelu päällä?"
                } else {
                    val time = LocalTime.now().format(DateTimeFormatter.ofPattern("HH:mm:ss"))
                    location = LocationResult(result.latitude, result.longitude, result.accuracy, time)
                    // Save after a successful fetch
                    store.save("%.4f, %.4f (klo %s)".format(result.latitude, result.longitude, time))
                }
            } catch (e: Exception) {
                message = "Sijainnin haku epäonnistui: ${e.message}"
            } finally {
                isLoading = false
            }
        }
    }

    // Activity Result API: asks the user and returns the decision
    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { grants ->
        val granted = grants[Manifest.permission.ACCESS_COARSE_LOCATION] == true ||
            grants[Manifest.permission.ACCESS_FINE_LOCATION] == true
        if (granted) {
            fetchLocation()
        } else {
            message = "Sijaintilupaa ei myönnetty. Muut toiminnot toimivat edelleen."
        }
    }

    SensorCard(title = "Sijainti") {
        Text(
            if (hasLocationPermission(context)) "Lupa: myönnetty" else "Lupa: ei myönnetty",
            style = MaterialTheme.typography.bodySmall
        )
        when {
            isLoading -> CircularProgressIndicator()
            location != null -> {
                Text("Latitude: %.4f".format(location!!.latitude))
                Text("Longitude: %.4f".format(location!!.longitude))
                Text("Tarkkuus: %.0f m".format(location!!.accuracy))
                Text("Päivitetty: ${location!!.time}", style = MaterialTheme.typography.bodySmall)
            }
        }
        message?.let { Text(it, color = MaterialTheme.colorScheme.error) }

        Text(
            "Edellinen tallennettu sijainti: ${savedLocation ?: "ei vielä tallennettu"}",
            style = MaterialTheme.typography.bodySmall
        )

        Button(
            onClick = {
                // Check only when the user starts the feature
                if (hasLocationPermission(context)) {
                    fetchLocation()
                } else {
                    permissionLauncher.launch(
                        arrayOf(
                            Manifest.permission.ACCESS_COARSE_LOCATION,
                            Manifest.permission.ACCESS_FINE_LOCATION
                        )
                    )
                }
            },
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Hae sijainti")
        }
    }
}
